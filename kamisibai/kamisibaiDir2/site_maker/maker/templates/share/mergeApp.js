
const MERGE_STORAGE_KEYS = {
    page: 'storyboard_merge_enabled',
    shuffle: 'storyboard_merge_shuffle_enabled',
    search: 'storyboard_merge_search_enabled',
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
        onChange = null,
    } = options;

    let enabled = defaultEnabled;

    const normalizeSpeaker = (card) => {
        const s = (card && typeof card.speaker === 'string') ? card.speaker.trim() : '';
        return s || 'UNK';
    };

    const isOtherCard = (card) => {
        if (typeof SpeakerFilterApp !== 'undefined' && typeof SpeakerFilterApp.isOtherSpeaker === 'function') {
            return SpeakerFilterApp.isOtherSpeaker(card);
        }
        return false;
    };

    const getButton = () => (buttonSelector ? document.querySelector(buttonSelector) : null);

    const syncUi = () => {
        const btn = getButton();
        if (!btn) return;
        btn.textContent = enabled ? 'ON' : 'OFF';
        btn.setAttribute('aria-pressed', enabled ? 'true' : 'false');
        btn.style.borderColor = inactiveBorderColor;
        btn.style.background = inactiveBgColor;
    };

    const mergeCards = (cards) => {
        const merged = [];
        let prevSpeaker = null;
        let prevIsOther = false;

        for (const card of cards) {
            const sp = normalizeSpeaker(card);
            const isOther = isOtherCard(card);
            const sim = Number(card.before_similarity);
            const canMerge =
                merged.length > 0 &&
                !isOther &&
                !prevIsOther &&
                Number.isFinite(sim) &&
                sim >= similarityThreshold &&
                prevSpeaker === sp;

            if (canMerge) {
                const prev = merged[merged.length - 1];
                const nextText = String(card.text ?? '');
                prev.text = nextText ? `${prev.text}\n${nextText}` : prev.text;
                if (card.endTime) prev.endTime = card.endTime;
            } else {
                merged.push({
                    ...card,
                    text: String(card.text ?? ''),
                });
            }
            prevSpeaker = sp;
            prevIsOther = isOther;
        }

        return merged.map((card, idx) => ({
            ...card,
            page: Math.floor(idx / pageSize) + 1,
        }));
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
        mergeCards,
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