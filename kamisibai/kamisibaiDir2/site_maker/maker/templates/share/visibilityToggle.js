
const createVisibilityToggleApp = (storageKey, options = {}) => {
    const {
        defaultOpen = false,
        persist = true,
        targetSelector = null,
        toggleClass = 'is-open',
        buttonSelector = null,
        labelSelector = null,
        openText = '非表示',
        closeText = '表示',
        openIcon = null,
        closeIcon = null,
        activeBorderColor = '#0084ff',
        inactiveBorderColor = '#ddd',
        activeBgColor = '#e7f3ff',
        inactiveBgColor = '#fff',
        lockScrollMs = 800,
        onBeforeChange = null,
        onAfterChange = null,
    } = options;

    let isOpen = defaultOpen;

    const getTarget = () => (targetSelector ? document.querySelector(targetSelector) : null);
    const getButton = () => (buttonSelector ? document.querySelector(buttonSelector) : null);
    const getLabel = () => (labelSelector ? document.querySelector(labelSelector) : null);

    const syncUi = () => {
        const target = getTarget();
        const btn = getButton();
        const label = getLabel();

        if (target && toggleClass) {
            target.classList.toggle(toggleClass, isOpen);
        }
        if (btn) {
            const icon = isOpen ? openIcon : closeIcon;
            const text = isOpen ? openText : closeText;
            if (icon !== null) {
                btn.textContent = icon;
            } else if (text !== null) {
                btn.textContent = text;
            }
            btn.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
            btn.style.borderColor = isOpen ? activeBorderColor : inactiveBorderColor;
            btn.style.background = isOpen ? activeBgColor : inactiveBgColor;
        }
        if (label && openText !== null && closeText !== null) {
            label.textContent = isOpen ? openText : closeText;
        }
    };

    const setOpen = (nextOpen, meta = {}) => {
        const targetOpen = (typeof nextOpen === 'boolean') ? nextOpen : !isOpen;
        if (typeof onBeforeChange === 'function') {
            const allow = onBeforeChange(targetOpen, isOpen, meta);
            if (allow === false) return isOpen;
        }

        const prevOpen = isOpen;
        isOpen = targetOpen;

        if (persist && storageKey) {
            localStorage.setItem(storageKey, String(isOpen));
        }
        if (lockScrollMs > 0 && typeof ScrollService !== 'undefined') {
            ScrollService.lockUntil = Date.now() + lockScrollMs;
        }

        syncUi();

        if (typeof onAfterChange === 'function') {
            onAfterChange(isOpen, prevOpen, meta);
        }
        return isOpen;
    };

    return {
        get isOpen() { return isOpen; },
        init() {
            if (persist && storageKey) {
                const saved = localStorage.getItem(storageKey);
                if (saved !== null) {
                    isOpen = saved === 'true';
                }
            }
            syncUi();
        },
        sync: syncUi,
        setOpen,
        toggle(forceOpen, meta = {}) {
            const next = (typeof forceOpen === 'boolean') ? forceOpen : !isOpen;
            return setOpen(next, meta);
        },
        open(meta = {}) { return setOpen(true, meta); },
        close(meta = {}) { return setOpen(false, meta); },
    };
};