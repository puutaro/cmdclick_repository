const MERGE_STORAGE_KEYS = {
    page: 'storyboard_merge_mode',
    shuffle: 'storyboard_merge_shuffle_mode',
    search: 'storyboard_merge_search_mode',
};

const MERGE_MODES = ['off', 'mid', 'high', 'ultra'];

const MERGE_PANEL_ITEMS = [
    { value: 'ultra', label: 'ULTRA', desc: '超要約(L2)' },
    { value: 'high', label: 'HIGH', desc: '要約優先' },
    { value: 'mid', label: 'MID', desc: '集約本文' },
    { value: 'off', label: 'OFF', desc: '元分割' },
];

const normalizeMergeMode = (val, fallback = 'high') => {
    if (val === 'off' || val === 'mid' || val === 'high' || val === 'ultra') return val;
    if (val === true || val === 'true') return 'high';
    if (val === false || val === 'false') return 'off';
    return fallback;
};

const buildSourceTextMap = (rawAllData) => {
    const bySceneAndId = new Map();
    const byId = new Map();
    if (!Array.isArray(rawAllData)) return { bySceneAndId, byId };

    for (const entry of rawAllData) {
        if (!entry || !Array.isArray(entry.cards)) continue;
        const parentDir = String(entry.parentDir || '').replace(/^\/+|\/+$/g, '');
        for (const card of entry.cards) {
            if (!card) continue;
            const padId = String(card.id ?? '').padStart(6, '0');
            if (!padId) continue;
            const text = String(card.text ?? '');
            if (parentDir) bySceneAndId.set(`${parentDir}\0${padId}`, text);
            if (!byId.has(padId)) byId.set(padId, text);
        }
    }
    return { bySceneAndId, byId };
};

const resolveMergedTextFromIds = (card, parentDir, textIds, sourceMaps) => {
    if (Array.isArray(card.mergedText)) {
        const joined = card.mergedText.join('\n').trim();
        if (joined) return card.mergedText.join('\n');
    } else if (typeof card.mergedText === 'string' && card.mergedText.trim()) {
        return card.mergedText;
    }

    if (Array.isArray(textIds) && textIds.length > 0 && sourceMaps) {
        const lines = [];
        for (const id of textIds) {
            const padId = String(id ?? '').padStart(6, '0');
            const sceneText = parentDir ? sourceMaps.bySceneAndId.get(`${parentDir}\0${padId}`) : undefined;
            const resolved = (sceneText !== undefined) ? sceneText : sourceMaps.byId.get(padId);
            if (typeof resolved === 'string' && resolved.length > 0) {
                lines.push(resolved);
            }
        }
        if (lines.length > 0) return lines.join('\n');
    }

    return '';
};

const normalizeCardSpeakers = (card) => {
    const rawList = Array.isArray(card?.speakers)
        ? card.speakers
        : (typeof card?.speaker === 'string' ? [card.speaker] : []);
    const normalized = rawList
        .map(sp => String(sp ?? '').trim())
        .filter(Boolean);
    const unique = Array.from(new Set(normalized));
    return unique.length > 0 ? unique : ['UNK'];
};


const flattenIntegrateData = (rawIntegrate, pageSize = 50, mode = 'high', rawAllData = undefined) => {
    if (!Array.isArray(rawIntegrate)) return [];
    const out = [];
    const useSummary = mode === 'high' || mode === 'ultra';
    const sourceData = (rawAllData !== undefined)
        ? rawAllData
        : (typeof allData !== 'undefined' ? allData : []);
    const sourceMaps = buildSourceTextMap(sourceData);

    for (const entry of rawIntegrate) {
        if (!entry || !Array.isArray(entry.cards)) continue;
        const parentDir = String(entry.parentDir || '').replace(/^\/+|\/+$/g, '');

        for (let i = 0; i < entry.cards.length; i++) {
            const card = entry.cards[i] || {};
            const rawIds = Array.isArray(card.textIds)
                ? card.textIds
                : (Array.isArray(card.text) ? card.text : []);
            const textIds = rawIds
                .map(id => String(id ?? '').padStart(6, '0'))
                .filter(Boolean);
            const leadId = String(card.leadId ?? textIds[0] ?? card.inteId ?? i).padStart(6, '0');
            const summaryText = (typeof card.summary === 'string') ? card.summary : '';
            const mergedBody = resolveMergedTextFromIds(card, parentDir, textIds, sourceMaps);
            const rawTextFallback = (typeof card.text === 'string') ? card.text : '';
            const fallbackText = mergedBody || rawTextFallback || textIds.join('\n');
            const bodyText = useSummary ? (summaryText || fallbackText) : (fallbackText || summaryText);
            const speakers = normalizeCardSpeakers(card);

            out.push({
                ...card,
                id: leadId,
                inteId: String(card.inteId ?? String(i).padStart(6, '0')),
                textIds,
                parentDir,
                img: `scenes/${parentDir}/${leadId}/image.webp`,
                text: bodyText,
                summary: summaryText,
                speakers,
                mergeMode: mode,
                isIntegrated: true,
            });
        }
    }
    return out;
};

const createMergeApp = (storageKey = 'storyboard_merge_mode', options = {}) => {
    const {
        defaultMode = 'high',
        persist = true,
        buttonSelector = '#merge-toggle-btn',
        panelSelector = null,
        listSelector = null,
        radioName = null,
        pageSize = 50,
        activeBorderColor = '#0084ff',
        inactiveBorderColor = '#ddd',
        activeBgColor = '#e7f3ff',
        inactiveBgColor = '#fff',
        onChange = null,
    } = options;

    let mode = normalizeMergeMode(defaultMode, 'high');
    let panelOpen = false;
    let docBound = false;
    let renderedName = null;

    const getButton = () => (buttonSelector ? document.querySelector(buttonSelector) : null);
    const getPanel = () => (panelSelector ? document.querySelector(panelSelector) : null);
    const getList = () => (listSelector ? document.querySelector(listSelector) : null);
    const getRadioName = () => radioName || storageKey || 'merge_mode';

    const syncPanelChecked = () => {
        const listEl = getList();
        if (!listEl) return;
        listEl.querySelectorAll('input[type="radio"]').forEach(input => {
            input.checked = input.value === mode;
        });
    };

    const ensurePanelRendered = (force = false) => {
        const listEl = getList();
        if (!listEl) return;
        const nameAttr = getRadioName();
        const hasRadios = listEl.querySelector('input[type="radio"]') !== null;
        if (!force && hasRadios && renderedName === nameAttr) {
            syncPanelChecked();
            return;
        }

        listEl.innerHTML = MERGE_PANEL_ITEMS.map(item => {
            const checked = mode === item.value ? ' checked' : '';
            return (
                '<label class="speaker-option">' +
                    '<input type="radio" name="' + nameAttr + '" value="' + item.value + '"' + checked + '>' +
                    '<span class="speaker-name">' + item.label + '</span>' +
                    '<span class="speaker-pct">' + item.desc + '</span>' +
                '</label>'
            );
        }).join('');
        renderedName = nameAttr;

        listEl.querySelectorAll('input[type="radio"]').forEach(input => {
            input.addEventListener('change', (e) => {
                if (!e.target.checked) return;
                setMode(e.target.value, { source: 'panel' });
                closePanel();
            });
        });
    };

    const syncUi = () => {
        const btn = getButton();
        const panel = getPanel();
        if (panel) panel.classList.toggle('open', panelOpen);
        ensurePanelRendered(false);
        if (!btn) return;
        btn.textContent = mode.toUpperCase();
        btn.dataset.mergeMode = mode;
        btn.setAttribute('aria-expanded', panelOpen ? 'true' : 'false');
        const highlight = panelOpen || mode !== 'off';
        btn.style.borderColor = panelOpen ? activeBorderColor : inactiveBorderColor;
        btn.style.background = panelOpen ? activeBgColor : (highlight ? '#f5f9ff' : inactiveBgColor);
    };

    const closePanel = () => {
        if (!panelOpen) return;
        panelOpen = false;
        syncUi();
    };

    const togglePanel = () => {
        panelOpen = !panelOpen;
        syncUi();
    };

    const setMode = (nextMode, meta = {}) => {
        const prevMode = mode;
        const normalized = normalizeMergeMode(nextMode, prevMode);
        if (normalized === prevMode) {
            syncPanelChecked();
            syncUi();
            return mode;
        }
        mode = normalized;
        if (persist && storageKey) {
            try { localStorage.setItem(storageKey, mode); } catch (_) {}
        }
        syncUi();
        if (typeof onChange === 'function') {
            onChange(mode, prevMode, meta);
        }
        return mode;
    };

    const bindOutsideClick = () => {
        if (docBound) return;
        docBound = true;
        document.addEventListener('mousedown', (e) => {
            if (!panelOpen) return;
            const btn = getButton();
            const panel = getPanel();
            const wrap = btn ? btn.closest('.merge-filter-wrap, .speaker-filter-wrap') : null;
            if ((wrap && wrap.contains(e.target)) || (panel && panel.contains(e.target))) return;
            closePanel();
        });
    };

    return {
        get storageKey() { return storageKey; },
        getMode: () => mode,
        isEnabled: () => mode !== 'off',
        fromIntegrateData: (rawIntegrate, rawAllData) => flattenIntegrateData(rawIntegrate, pageSize, mode, rawAllData),
        sync: syncUi,
        setMode,
        togglePanel,
        closePanel,
        init: function() {
            if (persist && storageKey) {
                try {
                    const saved = localStorage.getItem(storageKey);
                    if (saved !== null) mode = normalizeMergeMode(saved, mode);
                } catch (_) {}
            }
            bindOutsideClick();
            ensurePanelRendered(true);
            syncUi();
        },
        cycle: function() {
            const idx = MERGE_MODES.indexOf(mode);
            const next = MERGE_MODES[(idx + 1) % MERGE_MODES.length];
            return setMode(next, { source: 'cycle' });
        },
    };
};