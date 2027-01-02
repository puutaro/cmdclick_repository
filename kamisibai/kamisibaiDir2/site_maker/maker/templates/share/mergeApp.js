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

const CARD_TEXT_RANKS = {
    OFF: 'off',
    LOW: 'low',
    HIGH: 'high',
};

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

const resolveSourceTextById = (parentDir, textId, sourceMaps) => {
    const padId = String(textId ?? '').padStart(6, '0');
    if (!padId || !sourceMaps) return '';
    const sceneText = parentDir ? sourceMaps.bySceneAndId.get(`${parentDir}\0${padId}`) : undefined;
    const resolved = (sceneText !== undefined) ? sceneText : sourceMaps.byId.get(padId);
    return typeof resolved === 'string' ? resolved : '';
};

const normalizeTextInfos = (card, parentDir, sourceMaps) => {
    if (Array.isArray(card?.textInfos) && card.textInfos.length > 0) {
        return card.textInfos.map((info) => {
            const speaker = String(info?.speaker ?? '').trim() || 'UNK';
            const textId = String(info?.textId ?? '').padStart(6, '0');
            const text = resolveSourceTextById(parentDir, textId, sourceMaps);
            return { speaker, textId, text };
        });
    }

    const rawIds = Array.isArray(card?.textIds)
        ? card.textIds
        : (Array.isArray(card?.text) ? card.text : []);
    const fallbackSpeaker = String(card?.speaker ?? '').trim() || 'UNK';
    return rawIds.map((id) => {
        const textId = String(id ?? '').padStart(6, '0');
        return {
            speaker: fallbackSpeaker,
            textId,
            text: resolveSourceTextById(parentDir, textId, sourceMaps),
        };
    });
};

const PUNCTUATION_BREAK_RE = /([、。])/;
const MIN_PUNCT_BREAK_LENGTH = 15;

const wrapLongPunctuationSegments = (text, minLength = MIN_PUNCT_BREAK_LENGTH) => {
    const raw = String(text ?? '');
    if (!raw) return '';

    const normalized = raw.replace(/\r\n?/g, '\n');
    return normalized.split('\n').map((line) => {
        if (!line) return line;

        const parts = line.split(PUNCTUATION_BREAK_RE);
        let out = '';
        let segmentLength = 0;

        for (let i = 0; i < parts.length; i += 2) {
            const chunk = parts[i] ?? '';
            const punct = parts[i + 1] ?? '';

            out += chunk;
            segmentLength += chunk.length;

            if (!punct) break;

            out += punct;
            segmentLength += punct.length;

            // 同じ行内に残りの文字があるか（元の改行直前・末尾なら改行しない）
            const restInLine = parts[i + 2] ?? '';
            const hasRemainingText = restInLine.trim().length > 0;
            if (!hasRemainingText) continue;

            const shouldBreak = punct === '。' || segmentLength >= minLength;
            if (shouldBreak) {
                out += '\n';
                segmentLength = 0;
            }
        }

        return out;
    }).join('\n');
};

const buildIntegratedCardText = (card, textInfos, speakers, mode) => {
    const summaryText = (typeof card?.summary === 'string') ? card.summary.trim() : '';
    const useSummary = (mode === 'high' || mode === 'ultra') && card?.isByAiSummary === true && summaryText.length > 0;
    const isMultiSpeaker = speakers.length > 1;

    let result = '';
    if (useSummary) {
        if (isMultiSpeaker) {
            result = `${speakers.join('/')}:\n${summaryText}`;
        } else {
            result = `${speakers[0] || 'UNK'}: ${summaryText}`;
        }
    } else if (!isMultiSpeaker) {
        const speaker = speakers[0] || 'UNK';
        const joined = textInfos.map(item => item.text).filter(Boolean).join('\n');
        result = `${speaker}: ${joined}`;
    } else {
        result = textInfos
            .map(item => `${item.speaker}：「${item.text}」`)
            .join('\n');
    }

    return wrapLongPunctuationSegments(result);
};

// トップレベルの const textRank = ... は削除し、flattenIntegrateData のループ内で算出する
const flattenIntegrateData = (rawIntegrate, pageSize = 50, mode = 'high', rawAllData = undefined) => {
    if (!Array.isArray(rawIntegrate)) return [];
    const out = [];
    const sourceData = (rawAllData !== undefined)
        ? rawAllData
        : (typeof allData !== 'undefined' ? allData : []);
    const sourceMaps = buildSourceTextMap(sourceData);

    for (const entry of rawIntegrate) {
        if (!entry || !Array.isArray(entry.cards)) continue;
        const parentDir = String(entry.parentDir || '').replace(/^\/+|\/+$/g, '');

        for (let i = 0; i < entry.cards.length; i++) {
            const card = entry.cards[i] || {};
            const textInfos = normalizeTextInfos(card, parentDir, sourceMaps);
            const textIds = textInfos.map(item => item.textId).filter(Boolean);
            const leadId = String(card.leadId ?? textIds[0] ?? card.inteId ?? i).padStart(6, '0');

            const rawSpeakers = textInfos.map(item => item.speaker).filter(Boolean);
            const speakers = rawSpeakers.length > 0
                ? Array.from(new Set(rawSpeakers))
                : ['UNK'];

            const summaryText = (typeof card?.summary === 'string') ? card.summary.trim() : '';
            const useSummary = (mode === 'high' || mode === 'ultra') && card?.isByAiSummary === true && summaryText.length > 0;
            const isMerged = textIds.length > 1 || useSummary;
            const textRank = useSummary
                ? CARD_TEXT_RANKS.HIGH
                : (isMerged ? CARD_TEXT_RANKS.LOW : CARD_TEXT_RANKS.OFF);
            const bodyText = buildIntegratedCardText(card, textInfos, speakers, mode);

            out.push({
                ...card,
                id: leadId,
                inteId: String(card.inteId ?? String(i).padStart(6, '0')),
                textInfos,
                textIds,
                parentDir,
                img: `scenes/${parentDir}/${leadId}/image.webp`,
                text: bodyText,
                speakers,
                hasEmbeddedSpeakerLabel: true,
                mergeMode: mode,
                textRank,
                isIntegrated: true,
                rawSummary: summaryText,
                isByAiSummary: card?.isByAiSummary === true,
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