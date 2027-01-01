const createSpeakerFilterApp = (options = {}) => {
            const OTHER_KEY = '__OTHER__';
            const targets = Array.isArray(options.targets) ? options.targets : [];
            const globalName = options.globalName || 'SpeakerFilterApp';
            const onApply = typeof options.onApply === 'function' ? options.onApply : null;

            let totalCards = 0;
            let speakerCounts = new Map();
            let otherTotalCount = 0;
            let majorSpeakers = [];
            let otherSpeakers = new Set();
            let selectedKeys = new Set();
            let activeTargetKey = null;
            let initialized = false;

            const getCardSpeaker = (card) => {
                const s = (card && typeof card.speaker === 'string') ? card.speaker.trim() : '';
                return s || 'UNK';
            };

            const getSpeakerBucket = (speaker) => {
                return otherSpeakers.has(speaker) ? OTHER_KEY : speaker;
            };

            const formatPct = (count) => {
                if (!totalCards || count <= 0) return '0.0%';
                return ((count / totalCards) * 100).toFixed(1) + '%';
            };

            const getSourceCards = () => {
                const useIntegrated =
                    typeof options.getIntegratedCards === 'function'
                        ? options.getIntegratedCards()
                        : (
                            typeof MergeApp !== 'undefined' &&
                            MergeApp.isEnabled() &&
                            typeof integrateAllData !== 'undefined' &&
                            Array.isArray(integrateAllData) &&
                            integrateAllData.length > 0
                        );

                if (useIntegrated && typeof MergeApp !== 'undefined' && typeof MergeApp.fromIntegrateData === 'function') {
                    return MergeApp.fromIntegrateData(integrateAllData);
                }
                return (typeof allData !== 'undefined') ? flattenAllData(allData) : [];
            };

            const buildGroups = () => {
                const sourceCards = getSourceCards();
                totalCards = sourceCards.length;
                speakerCounts = new Map();

                for (const card of sourceCards) {
                    const sp = getCardSpeaker(card);
                    speakerCounts.set(sp, (speakerCounts.get(sp) || 0) + 1);
                }

                const cfgSpeakers = (typeof configData !== 'undefined' && Array.isArray(configData.speakers))
                    ? configData.speakers
                    : [];
                const ordered = [];
                const seen = new Set();
                for (const sp of cfgSpeakers) {
                    const key = String(sp || '').trim();
                    if (!key || seen.has(key) || !speakerCounts.has(key)) continue;
                    seen.add(key);
                    ordered.push(key);
                }
                for (const sp of Array.from(speakerCounts.keys()).sort()) {
                    if (seen.has(sp)) continue;
                    seen.add(sp);
                    ordered.push(sp);
                }

                majorSpeakers = [];
                otherSpeakers = new Set();
                otherTotalCount = 0;
                const threshold = totalCards * 0.05;

                for (const sp of ordered) {
                    const count = speakerCounts.get(sp) || 0;
                    if (count <= threshold) {
                        otherSpeakers.add(sp);
                        otherTotalCount += count;
                    } else {
                        majorSpeakers.push(sp);
                    }
                }

                selectedKeys = new Set(majorSpeakers);
                if (otherSpeakers.size > 0) {
                    selectedKeys.add(OTHER_KEY);
                }
            };

            const renderListTo = (listEl) => {
                if (!listEl) return;
                const items = majorSpeakers.map(sp => ({
                    key: sp,
                    name: sp,
                    pct: formatPct(speakerCounts.get(sp) || 0),
                }));
                if (otherSpeakers.size > 0) {
                    items.push({
                        key: OTHER_KEY,
                        name: '他',
                        pct: formatPct(otherTotalCount),
                    });
                }

                listEl.innerHTML = items.map(item => {
                    const checked = selectedKeys.has(item.key) ? ' checked' : '';
                    return (
                        '<label class="speaker-option">' +
                            '<input type="checkbox" value="' + escapeHtml(item.key) + '"' + checked +
                            ' onchange="' + globalName + '.onCheckChange(this.value, this.checked)">' +
                            '<span class="speaker-name">' + escapeHtml(item.name) + '</span>' +
                            '<span class="speaker-pct">' + escapeHtml(item.pct) + '</span>' +
                        '</label>'
                    );
                }).join('');
            };

            const syncTargetUi = (t) => {
                const isOpen = activeTargetKey === t.key;
                const panel = document.getElementById(t.panelId);
                if (panel) panel.classList.toggle('open', isOpen);

                const btn = document.getElementById(t.btnId);
                if (!btn) return;
                const totalKeys = majorSpeakers.length + (otherSpeakers.size > 0 ? 1 : 0);
                if (totalKeys > 0 && selectedKeys.size === totalKeys) {
                    btn.textContent = '全員';
                } else if (selectedKeys.size === 0) {
                    btn.textContent = '0人';
                } else {
                    btn.textContent = selectedKeys.size + '人';
                }
                btn.setAttribute('aria-expanded', isOpen ? 'true' : 'false');
                btn.style.borderColor = isOpen ? '#0084ff' : '#ddd';
                btn.style.background = isOpen ? '#e7f3ff' : '#fff';
            };

            const syncAllTargets = () => {
                for (const t of targets) {
                    renderListTo(document.getElementById(t.listId));
                    syncTargetUi(t);
                }
            };

            const applyFilter = () => {
                if (typeof onApply === 'function') {
                    onApply();
                }
            };

            return {
                init: function() {
                    if (initialized) return;
                    initialized = true;
                    buildGroups();
                    syncAllTargets();

                    document.addEventListener('mousedown', (e) => {
                        if (!activeTargetKey) return;
                        const clickedInside = targets.some(t => {
                            const wrap = document.querySelector(t.wrapSelector);
                            return wrap && wrap.contains(e.target);
                        });
                        if (!clickedInside) {
                            this.closePanel();
                        }
                    });
                },
                rebuild: function() {
                    if (!initialized) {
                        this.init();
                        return;
                    }
                    buildGroups();
                    syncAllTargets();
                },
                syncTargets: function() {
                    if (!initialized) return;
                    syncAllTargets();
                },
                togglePanel: function(targetKey) {
                    const nextKey = targetKey || (targets[0] && targets[0].key) || null;
                    activeTargetKey = (activeTargetKey === nextKey) ? null : nextKey;
                    targets.forEach(syncTargetUi);
                },
                closePanel: function() {
                    activeTargetKey = null;
                    targets.forEach(syncTargetUi);
                },
                onCheckChange: function(key, checked) {
                    if (checked) selectedKeys.add(key);
                    else selectedKeys.delete(key);
                    targets.forEach(syncTargetUi);
                    applyFilter();
                },
                selectAll: function() {
                    selectedKeys = new Set(majorSpeakers);
                    if (otherSpeakers.size > 0) selectedKeys.add(OTHER_KEY);
                    syncAllTargets();
                    applyFilter();
                },
                clearAll: function() {
                    selectedKeys.clear();
                    syncAllTargets();
                    applyFilter();
                },
                filterCards: function(cards) {
                    if (!initialized) return cards;
                    const totalKeys = majorSpeakers.length + (otherSpeakers.size > 0 ? 1 : 0);
                    if (totalKeys === 0 || selectedKeys.size === totalKeys) return cards;
                    if (selectedKeys.size === 0) return [];
                    return cards.filter(card => {
                        const sp = getCardSpeaker(card);
                        return selectedKeys.has(getSpeakerBucket(sp));
                    });
                },
                getDisplayLabel: function(card) {
                    if (!initialized) buildGroups();
                    const sp = getCardSpeaker(card);
                    return otherSpeakers.has(sp) ? '他' : sp;
                },
                isOtherSpeaker: function(card) {
                    if (!initialized) buildGroups();
                    const sp = getCardSpeaker(card);
                    return otherSpeakers.has(sp);
                },
            };
        };

        const SpeakerFilterApp = createSpeakerFilterApp({
            globalName: 'SpeakerFilterApp',
            targets: [
                {
                    key: 'main',
                    wrapSelector: '#main-footer .speaker-filter-wrap',
                    panelId: 'speaker-filter-panel',
                    listId: 'speaker-filter-list',
                    btnId: 'speaker-filter-btn',
                },
                {
                    key: 'search',
                    wrapSelector: '#search-dialog .speaker-filter-wrap',
                    panelId: 'search-speaker-filter-panel',
                    listId: 'search-speaker-filter-list',
                    btnId: 'search-speaker-filter-btn',
                },
            ],
            getIntegratedCards: () =>
                typeof MergeApp !== 'undefined' &&
                MergeApp.isEnabled() &&
                typeof integrateAllData !== 'undefined' &&
                Array.isArray(integrateAllData) &&
                integrateAllData.length > 0,
            onApply: () => {
                if (typeof ScrollService !== 'undefined') {
                    ScrollService.lockUntil = Date.now() + 800;
                    ScrollService.lastScrollY = 0;
                    try {
                        sessionStorage.setItem(window.location.pathname + '?page=1_scroll', '0');
                    } catch (_) {}
                }
                PageApp.renderPage(1, { updateUrl: true, push: false, scrollTop: true });
                if (typeof SearchApp !== 'undefined' && SearchApp.isActive() && SearchApp.currentQuery) {
                    SearchApp.renderSearch(SearchApp.currentQuery, 1);
                }
            },
        });

        const ShuffleSpeakerFilterApp = createSpeakerFilterApp({
            globalName: 'ShuffleSpeakerFilterApp',
            targets: [
                {
                    key: 'shuffle',
                    wrapSelector: '#shuffle-footer .speaker-filter-wrap',
                    panelId: 'shuffle-speaker-filter-panel',
                    listId: 'shuffle-speaker-filter-list',
                    btnId: 'shuffle-speaker-filter-btn',
                },
            ],
            getIntegratedCards: () =>
                typeof ShuffleMergeApp !== 'undefined' &&
                ShuffleMergeApp.isEnabled() &&
                typeof integrateAllData !== 'undefined' &&
                Array.isArray(integrateAllData) &&
                integrateAllData.length > 0,
            onApply: () => {
                if (typeof ShuffleApp !== 'undefined' && ShuffleApp.isOpen()) {
                    ShuffleApp.shuffle();
                }
            },
        });