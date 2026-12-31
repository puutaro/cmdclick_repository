
const createTextSizeApp = (storageKey, options = {}) => {
    const LEVELS = [
        { key: 'xl', label: '特', scale: 1.25 },
        { key: 'lg', label: '大', scale: 1 },
        { key: 'md', label: '中', scale: 0.85 },
        { key: 'sm', label: '小', scale: 0.7 },
    ];
    const defaultKey = options.defaultKey || 'lg';
    let idx = Math.max(0, LEVELS.findIndex(l => l.key === defaultKey));
    let dir = -1; // -1: 縮小側 (特->大->中->小), +1: 拡大側 (小->中->大->特)

    const resolveTarget = () => {
        if (typeof options.getTarget === 'function') return options.getTarget();
        if (options.targetSelector) return document.querySelector(options.targetSelector);
        return document.getElementById('card-container');
    };

    const resolveButtons = () => {
        if (typeof options.getButtons === 'function') return options.getButtons();
        if (options.buttonSelector) return document.querySelectorAll(options.buttonSelector);
        return document.querySelectorAll('#text-size-btn');
    };

    const normalizeKey = (raw) => LEVELS.some(l => l.key === raw) ? raw : defaultKey;

    const syncButtons = (level, currentDir = dir) => {
        const suffix = (level.key === 'md' || level.key === 'lg')
            ? (currentDir < 0 ? '⬆️' : '⬇️')
            : '';
        const text = level.label + suffix;
        Array.from(resolveButtons() || []).forEach(btn => {
            btn.textContent = text;
        });
    };

    return {
        key: defaultKey,
        init: function() {
            const saved = normalizeKey(localStorage.getItem(storageKey));
            idx = LEVELS.findIndex(l => l.key === saved);
            if (idx < 0) idx = Math.max(0, LEVELS.findIndex(l => l.key === defaultKey));
            dir = (idx === LEVELS.length - 1) ? 1 : -1;
            this.apply(LEVELS[idx].key);
        },
        cycle: function() {
            if (typeof ScrollService !== 'undefined') {
                ScrollService.lockUntil = Date.now() + 800;
            }
            let nextIdx = idx + dir;
            if (nextIdx < 0) {
                dir = 1;
                nextIdx = 1;
            } else if (nextIdx >= LEVELS.length) {
                dir = -1;
                nextIdx = LEVELS.length - 2;
            }
            idx = nextIdx;
            const level = LEVELS[idx];
            if (storageKey) {
                localStorage.setItem(storageKey, level.key);
            }
            this.apply(level.key);
        },
        apply: function(key, currentDir = dir) {
            const safeKey = normalizeKey(key);
            const level = LEVELS.find(l => l.key === safeKey) || LEVELS[1];
            this.key = level.key;
            const target = resolveTarget();
            if (target) {
                target.style.setProperty('--text-scale', String(level.scale));
            }
            syncButtons(level, currentDir);
        },
    };
};
