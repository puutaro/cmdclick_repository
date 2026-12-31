const shuffleHtml = "\n<div id=\"shuffle-dialog\" role=\"dialog\" aria-label=\"シャッフル表示\">\n    <div id=\"shuffle-cards-container\" class=\"cols-1\"></div>\n    <div id=\"shuffle-footer\">\n        <div class=\"shuffle-toolbar-row\" aria-label=\"シャッフル表示設定\">\n            <div class=\"footer-control-item\">\n                <div class=\"col-control-box\" style=\"touch-action: manipulation; user-select: none;\">\n                    <button type=\"button\" class=\"col-btn\" title=\"列を減らす\" onclick=\"ShuffleApp.changeCols(-1)\">-</button>\n                    <button type=\"button\" class=\"col-btn\" title=\"列を増やす\" onclick=\"ShuffleApp.changeCols(1)\">+</button>\n                </div>\n                <span class=\"control-label\" id=\"shuffle-cols-label\">列数：1</span>\n            </div>\n            <div class=\"footer-control-item\">\n                <button type=\"button\" class=\"img-size-btn\" data-shuffle-img-scale-btn title=\"画像サイズを切り替え\" onclick=\"ShuffleImgScaleApp.cycle()\">100%</button>\n                <span class=\"control-label\">画像サイズ</span>\n            </div>\n            <div class=\"footer-control-item\">\n                <button type=\"button\" class=\"img-size-btn\" data-shuffle-text-scale-btn title=\"文字サイズを切り替え\" onclick=\"ShuffleTextSizeApp.cycle()\">大</button>\n                <span class=\"control-label\">文字サイズ</span>\n            </div>\n            <div class=\"footer-control-item\">\n                <button type=\"button\" class=\"img-size-btn\" data-shuffle-reverse aria-pressed=\"false\" title=\"並び順を反転\" onclick=\"ShuffleApp.reverse()\">↕️</button>\n                <span class=\"control-label\">逆順</span>\n            </div>\n\n            <!-- 5個目以降（自動で上段） -->\n            <div class=\"footer-control-item speaker-filter-wrap\" data-speaker-filter-scope=\"shuffle\">\n                <div id=\"shuffle-speaker-filter-panel\" class=\"speaker-filter-panel\" role=\"dialog\" aria-label=\"シャッフル話者フィルタ\">\n                    <div id=\"shuffle-speaker-filter-list\" class=\"speaker-filter-list\"></div>\n                    <div class=\"speaker-filter-footer\">\n                        <button type=\"button\" class=\"speaker-action-btn\" onclick=\"SpeakerFilterApp.selectAll()\">全選択</button>\n                        <button type=\"button\" class=\"speaker-action-btn\" onclick=\"SpeakerFilterApp.clearAll()\">全解除</button>\n                    </div>\n                </div>\n                <button type=\"button\" class=\"img-size-btn\" id=\"shuffle-speaker-filter-btn\" aria-expanded=\"false\" title=\"話者で絞り込み\" onclick=\"SpeakerFilterApp.togglePanel('shuffle')\">全員</button>\n                <span class=\"control-label\">話者</span>\n            </div>\n        </div>\n\n        <div class=\"shuffle-main-row\">\n            <div class=\"footer-control-item\">\n                <button type=\"button\" class=\"img-size-btn\" title=\"再シャッフル\" onclick=\"ShuffleApp.shuffle()\">🔀</button>\n                <span class=\"control-label\">シャッフル</span>\n            </div>\n            <div class=\"footer-control-item\">\n                <div class=\"col-control-box\" style=\"touch-action: manipulation; user-select: none;\">\n                    <button type=\"button\" data-shuffle-delta=\"-1\" class=\"col-btn\" title=\"積載数を減らす\">-</button>\n                    <button type=\"button\" data-shuffle-delta=\"1\" class=\"col-btn\" title=\"積載数を増やす\">+</button>\n                </div>\n                <span class=\"control-label\" id=\"shuffle-capacity-label\">カード数：-</span>\n            </div>\n            <div class=\"footer-control-item\">\n                <button type=\"button\" class=\"img-size-btn\" id=\"shuffle-toolbar-toggle-btn\" aria-expanded=\"false\" title=\"ツールバーの表示切替\" onclick=\"ShuffleApp.toggleToolbar()\">表示</button>\n                <span class=\"control-label\" id=\"shuffle-toolbar-toggle-label\">表示</span>\n            </div>\n            <div class=\"footer-control-item\">\n                <button type=\"button\" class=\"img-size-btn\" title=\"閉じる\" onclick=\"ShuffleApp.close()\">✕</button>\n                <span class=\"control-label\">閉じる</span>\n            </div>\n        </div>\n    </div>\n</div>";

let shuffleImgScaleInitialized = false;
let shuffleTextSizeInitialized = false;

const SHUFFLE_PATH_BASE = (() => {
    const p = window.location.pathname;
    const base = p.substring(0, p.lastIndexOf('/'));
    return base || 'root';
})();

const ShuffleApp = (() => {
    let capacity = null;
    let currentPicked = [];
    let reversed = false;
    let toolbarOpen = false;
    let cols = 1;

    const STORAGE_KEY = 'storyboard_shuffle_capacity_' + SHUFFLE_PATH_BASE;
    const REVERSE_STORAGE_KEY = 'storyboard_shuffle_reverse_' + SHUFFLE_PATH_BASE;
    const COLS_KEY = 'storyboard_shuffle_cols_' + SHUFFLE_PATH_BASE;

    const MIN_CAPACITY = 1;
    const MAX_CAPACITY = 500;
    const DEFAULT_CAPACITY = 50;

    const clampCapacity = (val) => {
        const num = parseInt(val, 10);
        const base = Number.isFinite(num) ? num : DEFAULT_CAPACITY;
        return Math.min(Math.max(MIN_CAPACITY, base), MAX_CAPACITY);
    };

    const syncCapacityLabel = () => {
        const el = document.getElementById('shuffle-capacity-label');
        if (!el) return;
        const current = (capacity !== null) ? capacity : DEFAULT_CAPACITY;
        el.textContent = 'カード数：' + current;
    };

    const syncReverseButton = () => {
        const btn = document.querySelector('#shuffle-footer [data-shuffle-reverse]');
        if (!btn) return;
        btn.setAttribute('aria-pressed', reversed ? 'true' : 'false');
        btn.style.borderColor = reversed ? '#0084ff' : '#ddd';
        btn.style.background = reversed ? '#e7f3ff' : '#fff';
    };

    const syncToolbarUi = () => {
        const dialog = document.getElementById('shuffle-dialog');
        const btn = document.getElementById('shuffle-toolbar-toggle-btn');
        const label = document.getElementById('shuffle-toolbar-toggle-label');
        if (dialog) dialog.classList.toggle('toolbar-open', toolbarOpen);
        if (btn) {
            btn.textContent = toolbarOpen ? '🔽' : '🔼';
            btn.setAttribute('aria-expanded', toolbarOpen ? 'true' : 'false');
            btn.style.borderColor = toolbarOpen ? '#0084ff' : '#ddd';
            btn.style.background = toolbarOpen ? '#e7f3ff' : '#fff';
        }
        if (label) label.textContent = toolbarOpen ? '非表示' : '表示';
        };

        const syncScaleButtons = () => {
            const colsLabel = document.getElementById('shuffle-cols-label');
            if (colsLabel) colsLabel.textContent = '列数：' + cols;
        };

        const syncLayoutVars = (container) => {
            container.style.setProperty('--grid-cols', String(cols));
        container.classList.toggle('cols-1', cols === 1);
    };

    const pickByIntervals = (data, slots) => {
        const total = data.length;
        if (total === 0) return [];
        const safeSlots = Math.max(1, slots);
        const picked = [];
        for (let i = 0; i < safeSlots; i++) {
            const start = Math.floor((i * total) / safeSlots);
            const end = Math.max(start + 1, Math.floor(((i + 1) * total) / safeSlots));
            const safeStart = Math.min(start, total - 1);
            const safeEnd = Math.min(end, total);
            const randIdx = safeStart + Math.floor(Math.random() * (safeEnd - safeStart));
            picked.push(data[randIdx]);
        }
        return picked;
    };

    const HOLD_DELAY_MS = 350;
    const HOLD_INTERVAL_MS = 80;
    let holdDelayTimer = null;
    let holdIntervalTimer = null;
    let holdTriggered = false;
    let activePointerId = null;
    let activeBtn = null;

    const stopHold = () => {
        if (holdDelayTimer !== null) { clearTimeout(holdDelayTimer); holdDelayTimer = null; }
        if (holdIntervalTimer !== null) { clearInterval(holdIntervalTimer); holdIntervalTimer = null; }
        if (activeBtn && activePointerId !== null && activeBtn.hasPointerCapture?.(activePointerId)) {
            activeBtn.releasePointerCapture(activePointerId);
        }
        activePointerId = null;
        activeBtn = null;
    };

    const applyCapacityDelta = (delta, { redraw = true } = {}) => {
        const current = ShuffleApp.getCapacity();
        const next = clampCapacity(current + delta);
        const changed = next !== capacity;
        capacity = next;
        localStorage.setItem(STORAGE_KEY, String(capacity));
        syncCapacityLabel();
        if (redraw && changed && ShuffleApp.isOpen()) {
            ShuffleApp.shuffle();
        }
    };

    const bindCapacityButtons = () => {
        const buttons = document.querySelectorAll('#shuffle-footer [data-shuffle-delta]');
        buttons.forEach((btn) => {
            if (btn.dataset.holdBound === '1') return;
            btn.dataset.holdBound = '1';
            const delta = parseInt(btn.dataset.shuffleDelta, 10) || 0;

            btn.addEventListener('pointerdown', (e) => {
                if (e.button !== 0 && e.pointerType === 'mouse') return;
                e.preventDefault();
                stopHold();
                holdTriggered = false;
                activePointerId = e.pointerId;
                activeBtn = btn;
                btn.setPointerCapture?.(e.pointerId);
                applyCapacityDelta(delta, { redraw: false });

                holdDelayTimer = setTimeout(() => {
                    holdTriggered = true;
                    holdIntervalTimer = setInterval(() => {
                        applyCapacityDelta(delta, { redraw: false });
                    }, HOLD_INTERVAL_MS);
                }, HOLD_DELAY_MS);
            });

            const finish = () => {
                if (activeBtn !== btn) return;
                const wasHeld = holdTriggered;
                stopHold();
                if (ShuffleApp.isOpen()) {
                    ShuffleApp.shuffle();
                } else if (!wasHeld) {
                    syncCapacityLabel();
                }
            };

            btn.addEventListener('pointerup', finish);
            btn.addEventListener('pointercancel', finish);
            btn.addEventListener('lostpointercapture', stopHold);
            btn.addEventListener('contextmenu', (e) => e.preventDefault());
        });
    };

    return {
        isOpen: () => ShuffleOverlayApp.isOpen,
        syncScaleButtons,

        init: function() {
            this.ensureMountDom();
            const savedCap = localStorage.getItem(STORAGE_KEY);
            capacity = clampCapacity(savedCap);
            if (savedCap === null) localStorage.setItem(STORAGE_KEY, String(capacity));

            reversed = localStorage.getItem(REVERSE_STORAGE_KEY) === 'true';
            const savedCols = parseInt(localStorage.getItem(COLS_KEY) || '', 10);
            cols = Number.isFinite(savedCols) ? Math.min(Math.max(1, savedCols), 10) : 1;

            syncCapacityLabel();
            syncReverseButton();
            syncScaleButtons();
            bindCapacityButtons();
            ShuffleToolbarApp.init();
            ShuffleImgScaleApp.init();
            ShuffleTextSizeApp.init();
        },

        toggleToolbar: function(forceOpen) {
            ShuffleToolbarApp.toggle(forceOpen);
        },

        changeCols: function(delta) {
            cols = Math.min(Math.max(1, cols + delta), 10);
            localStorage.setItem(COLS_KEY, String(cols));
            syncScaleButtons();
            const container = document.getElementById('shuffle-cards-container');
            if (container) syncLayoutVars(container);
        },

        getCapacity: function() {
            if (capacity === null) this.init();
            capacity = clampCapacity(capacity);
            syncCapacityLabel();
            return capacity;
        },

        open: function() {
            this.ensureMountDom();
            if (typeof AddonBarApp !== 'undefined') AddonBarApp.toggle(false);
            if (typeof SearchApp !== 'undefined' && SearchApp.isActive()) {
                SearchApp.exitSearchMode();
            }
            ShuffleOverlayApp.open({ fromPopstate: false });
        },

        renderPicked: function(all, picked) {
            const container = document.getElementById('shuffle-cards-container');
            if (!container) return;
            syncLayoutVars(container);

            const totalAll = all.length || 1;
            const indexByKey = new Map();
            all.forEach((item, i) => {
                const key = `${item.parentDir || ''}\0${String(item.id).padStart(6, '0')}`;
                if (!indexByKey.has(key)) indexByKey.set(key, i);
            });

            container.innerHTML = picked.map((d) => {
                const padId = String(d.id).padStart(6, '0');
                const sceneParam = d.parentDir ? 'scene=' + encodeURIComponent(d.parentDir) + '&' : '';
                const zoomUrl = 'html/zoom.html?' + sceneParam + 'id=' + encodeURIComponent(padId);
                const timeText = (d.startTime && d.endTime)
                    ? `${d.startTime} - ${d.endTime}`
                    : (d.startTime || d.endTime || d.time || '');
                const key = `${d.parentDir || ''}\0${padId}`;
                const globalIdx = indexByKey.get(key);
                const totalPct = (typeof globalIdx === 'number')
                    ? Math.round(((globalIdx + 1) / totalAll) * 100)
                    : 0;

                const speakerLabel = (typeof SpeakerFilterApp !== 'undefined' && typeof SpeakerFilterApp.getDisplayLabel === 'function') ? SpeakerFilterApp.getDisplayLabel(d) : '';
                const bodyText = speakerLabel ? `${speakerLabel}: ${d.text || ''}` : (d.text || '');

                return (
                    '<div class="card">' +
                        '<a href="' + escapeHtml(zoomUrl) + '" class="img-link" onclick="return openZoomLink(\'' + escapeHtml(zoomUrl) + '\');">' +
                            '<img src="' + escapeHtml(d.img || '') + '" class="thumb">' +
                        '</a>' +
                        '<div class="content">' +
                            '<div class="timestamp-row">' +
                                '<div class="timestamp">' + escapeHtml(timeText) + '</div>' +
                                '<span class="card-progress">' + totalPct + '%</span>' +
                            '</div>' +
                            '<div class="text">' + escapeHtml(bodyText) + '</div>' +
                        '</div>' +
                    '</div>'
                );
            }).join('');
            container.scrollTop = 0;

            container.classList.remove('is-fading');
            void container.offsetWidth;
            container.classList.add('is-fading');
        },

        shuffle: function() {
            if (typeof PageApp === 'undefined') return;
            const all = PageApp.getData();
            const slots = this.getCapacity();
            if (all.length === 0) {
                currentPicked = [];
                this.renderPicked([], []);
                return;
            }
            const picked = pickByIntervals(all, slots).slice();
            currentPicked = reversed ? picked.reverse() : picked;
            this.renderPicked(all, currentPicked);
        },

        reverse: function() {
            if (typeof PageApp === 'undefined') return;
            reversed = !reversed;
            localStorage.setItem(REVERSE_STORAGE_KEY, String(reversed));
            syncReverseButton();
            if (!currentPicked.length) {
                this.shuffle();
                return;
            }
            currentPicked = currentPicked.slice().reverse();
            this.renderPicked(PageApp.getData(), currentPicked);
        },

        close: function(fromPopstate = false) {
            if (!this.isOpen()) return;
            if (typeof SpeakerFilterApp !== 'undefined' && typeof SpeakerFilterApp.closePanel === 'function') {
                SpeakerFilterApp.closePanel();
            }
            ShuffleOverlayApp.close({ fromPopstate });
        },
        ensureMountDom: function() {
            const shuffleOverlay = document.getElementById('shuffle-overlay');
            if (!shuffleOverlay) return null;

            if (!document.getElementById('shuffle-style')) {
                const link = document.createElement('link');
                link.id = 'shuffle-style';
                link.rel = 'stylesheet';
                link.href = 'css/shuffleCss.css';
                document.head.appendChild(link);
            }

            if (!shuffleOverlay.querySelector('#shuffle-dialog') && typeof shuffleHtml === 'string') {
                shuffleOverlay.innerHTML = shuffleHtml.replace(/<style[\s\S]*?<\/style>/gi, '');
            }
            if (shuffleOverlay.querySelector('#shuffle-dialog')) {
                layoutToolbarRowsByCount(shuffleOverlay.querySelector('.shuffle-toolbar-row'), 4);
            }

            if (shuffleOverlay.querySelector('#shuffle-dialog') && typeof ShuffleImgScaleApp !== 'undefined' && ShuffleImgScaleApp) {
                if (!shuffleImgScaleInitialized) {
                    ShuffleImgScaleApp.init();
                    shuffleImgScaleInitialized = true;
                } else {
                    ShuffleImgScaleApp.apply(ShuffleImgScaleApp.scale);
                }
            }

            if (shuffleOverlay.querySelector('#shuffle-dialog') && typeof ShuffleTextSizeApp !== 'undefined' && ShuffleTextSizeApp) {
                if (!shuffleTextSizeInitialized) {
                    ShuffleTextSizeApp.init();
                    shuffleTextSizeInitialized = true;
                } else {
                    ShuffleTextSizeApp.apply(ShuffleTextSizeApp.key);
                }
            }
            if (shuffleOverlay.querySelector('#shuffle-dialog') && typeof SpeakerFilterApp !== 'undefined' && typeof SpeakerFilterApp.syncTargets === 'function') {
                SpeakerFilterApp.syncTargets();
            }

            return shuffleOverlay;
        },
    };
})();

const ShuffleImgScaleApp = createImgScaleApp('storyboard_shuffle_img_scale_' + SHUFFLE_PATH_BASE, {
    targetSelector: '#shuffle-cards-container',
    buttonSelector: '#shuffle-footer [data-shuffle-img-scale-btn]',
});

const ShuffleTextSizeApp = createTextSizeApp('storyboard_shuffle_text_scale_' + SHUFFLE_PATH_BASE, {
    defaultKey: 'lg',
    targetSelector: '#shuffle-cards-container',
    buttonSelector: '#shuffle-footer [data-shuffle-text-scale-btn]',
});

const ShuffleToolbarApp = createVisibilityToggleApp(
    null,
    {
        defaultOpen: false,
        persist: false,
        targetSelector: '#shuffle-dialog',
        toggleClass: 'toolbar-open',
        buttonSelector: '#shuffle-toolbar-toggle-btn',
        labelSelector: '#shuffle-toolbar-toggle-label',
        openIcon: '🔽',
        closeIcon: '🔼',
        openText: '非表示',
        closeText: '表示',
        lockScrollMs: 0,
        onBeforeChange: (nextOpen) => {
            if (!nextOpen && typeof SpeakerFilterApp !== 'undefined' && typeof SpeakerFilterApp.closePanel === 'function') {
                SpeakerFilterApp.closePanel();
            }
        },
    }
);

const ShuffleOverlayApp = createVisibilityToggleApp(null, {
    defaultOpen: false,
    persist: false,
    targetSelector: 'body',
    toggleClass: 'shuffle-mode',
    lockScrollMs: 800,
    onAfterChange: (nextOpen, _prevOpen, meta = {}) => {
        if (nextOpen) {
            ShuffleToolbarApp.close();
            ShuffleApp.syncScaleButtons();
            if (!meta.fromPopstate) {
                history.pushState({ mode: 'shuffle' }, '');
            }
            ShuffleApp.shuffle();
            return;
        }
        currentPicked = [];
        const container = document.getElementById('shuffle-cards-container');
        if (container) container.innerHTML = '';
        if (!meta.fromPopstate && history.state && history.state.mode === 'shuffle') {
            history.back();
        }
    },
});
