
const MERGE_STORAGE_KEYS = {
    page: 'storyboard_merge_enabled',
    shuffle: 'storyboard_merge_shuffle_enabled',
    search: 'storyboard_merge_search_enabled',
};

const flattenIntegrateData = (rawIntegrate, pageSize = 50) => {
    if (!Array.isArray(rawIntegrate)) return [];
    const out = [];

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
            const fallbackText = rawIds.length > 0 ? textIds.join('\n') : String(card.text ?? '');

            out.push({
                ...card,
                id: leadId,
                inteId: String(card.inteId ?? String(i).padStart(6, '0')),
                textIds,
                parentDir,
                img: `scenes/${parentDir}/${leadId}/image.webp`,
                text: summaryText || fallbackText,
                summary: summaryText,
                isIntegrated: true,
                page: Math.floor(out.length / pageSize) + 1,
            });
        }
    }
    return out;
};

const createMergeApp = (storageKey = 'storyboard_merge_enabled', options = {}) => {
    const {
        defaultEnabled = true,
        persist = true,
        buttonSelector = '#merge-toggle-btn',
        similarityThreshold = 0.9,
        pageSize = 50,
        activeBorderColor = '#0084ff',
        inactiveBorderColor = '#ddd',
        activeBgColor = '#e7f3ff',
        inactiveBgColor = '#fff',
        isOtherSpeaker = null,
        onChange = null,
    } = options;

    let enabled = defaultEnabled;
    
    const getButton = () => (buttonSelector ? document.querySelector(buttonSelector) : null);

    const syncUi = () => {
        const btn = getButton();
        if (!btn) return;
        btn.textContent = enabled ? 'ON' : 'OFF';
        btn.setAttribute('aria-pressed', enabled ? 'true' : 'false');
        btn.style.borderColor = inactiveBorderColor;
        btn.style.background = inactiveBgColor;
    };

    const setEnabled = (nextEnabled, meta = {}) => {
        enabled = Boolean(nextEnabled);
        if (persist && storageKey) {
            try {
                localStorage.setItem(storageKey, String(enabled));
            } catch (_) {}
        }
        syncUi();

        if (typeof onChange === 'function') {
            onChange(enabled, meta);
        }
        return enabled;
    };

    return {
        get storageKey() { return storageKey; },
        isEnabled: () => enabled,
        fromIntegrateData: (rawIntegrate) => flattenIntegrateData(rawIntegrate, pageSize),
        sync: syncUi,
        setEnabled,
        init: function() {
            if (persist && storageKey) {
                try {
                    const saved = localStorage.getItem(storageKey);
                    if (saved !== null) {
                        enabled = saved === 'true';
                    }
                } catch (_) {}
            }
            syncUi();
        },
        toggle: function(forceEnabled) {
            const next = (typeof forceEnabled === 'boolean') ? forceEnabled : !enabled;
            return setEnabled(next, { source: 'toggle' });
        },
    };
};