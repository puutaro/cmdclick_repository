
const createImgScaleApp = (storageKey, options = {}) => {
    const ORDER = [1, 0.5, 0.25]; // 100% -> 50% -> 25% -> 50% -> 100%
    const SLOT_WIDTH_MAP = {
        1: '45%',
        0.5: '30%',
        0.25: '15%',
    };
    let idx = 0;
    let dir = -1; // -1: 縮小側, +1: 拡大側

    const resolveTarget = () => {
        if (typeof options.getTarget === 'function') return options.getTarget();
        if (options.targetSelector) return document.querySelector(options.targetSelector);
        return document.documentElement;
    };

    const resolveButtons = () => {
        if (typeof options.getButtons === 'function') return options.getButtons();
        if (options.buttonSelector) return document.querySelectorAll(options.buttonSelector);
        return document.querySelectorAll('[data-img-scale-btn]');
    };

    const normalizeScale = (raw) => {
        const num = typeof raw === 'number' ? raw : parseFloat(raw);
        return ORDER.includes(num) ? num : 1;
    };

    const formatLabel = (scale, currentDir) => {
        const pct = Math.round(scale * 100);
        if (scale === 0.5) {
            return pct + '%' + (currentDir < 0 ? '⬆️' : '⬇️');
        }
        return pct + '%';
    };

    const syncButtons = (scale, currentDir = dir) => {
        const safe = normalizeScale(scale);
        const label = formatLabel(safe, currentDir);
        Array.from(resolveButtons() || []).forEach(btn => {
            btn.textContent = label;
        });
    };

    return {
        scale: 1,
        init: function() {
            const saved = normalizeScale(localStorage.getItem(storageKey));
            idx = ORDER.indexOf(saved);
            if (idx < 0) idx = 0;
            dir = (idx === ORDER.length - 1) ? 1 : -1;
            this.scale = ORDER[idx];
            this.apply(this.scale);
        },
        cycle: function() {
            if (typeof ScrollService !== 'undefined') {
                ScrollService.lockUntil = Date.now() + 800;
            }
            let nextIdx = idx + dir;
            if (nextIdx < 0) {
                dir = 1;
                nextIdx = 1;
            } else if (nextIdx >= ORDER.length) {
                dir = -1;
                nextIdx = ORDER.length - 2;
            }
            idx = nextIdx;
            this.scale = ORDER[idx];
            localStorage.setItem(storageKey, String(this.scale));
            this.apply(this.scale);
        },
        apply: function(scale, currentDir = dir) {
            const safe = normalizeScale(scale);
            this.scale = safe;
            const target = resolveTarget();
            if (target) {
                target.style.setProperty('--img-scale', String(safe));
                target.style.setProperty('--img-slot-width', SLOT_WIDTH_MAP[safe] || '45%');
            }
            syncButtons(safe, currentDir);
        },
    };
};