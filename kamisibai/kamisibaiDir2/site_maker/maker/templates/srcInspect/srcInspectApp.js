let prevBodyOverflow = null;

const SOURCE_INSPECT_DIR_NAME = (typeof toDirectoryNameKey === 'function')
    ? toDirectoryNameKey()
    : 'root';

const SourceInspectApp = (() => {
    const STORAGE_PREFIX = 'storyboard_inspect_' + SOURCE_INSPECT_DIR_NAME + '_';
    const KEYS = {
        cols: STORAGE_PREFIX + 'cols',
        reverse: STORAGE_PREFIX + 'reverse',
    };

    let sourceCard = null;
    let currentCards = [];
    let cols = 1;
    let reversed = false;
    let isOpen = false;
    let isSyncingMode = false;
    let sourceIndexCache = null;
    let mergeApp = null;
    let toolbarApp = null;
    let imgScaleApp = null;
    let textSizeApp = null;
    let selectedSpeakers = new Set();
    let speakerPanelOpen = false;

    const getDefaultModeForRank = (rank) => {
        if (rank === 'high') return 'mid'; // 集約本文(low相当)
        return 'off'; // low から開いた場合は元分割(off)
    };

    const getAllSourceCards = () => {
        if (typeof allData === 'undefined' || typeof flattenAllData !== 'function') return [];
        return flattenAllData(allData);
    };

    const getSourceIndex = () => {
        if (sourceIndexCache) return sourceIndexCache;
        const allFlat = getAllSourceCards();
        const byKey = new Map();
        const byId = new Map();
        for (const c of allFlat) {
            const padId = String(c.id ?? '').padStart(6, '0');
            const dir = String(c.parentDir || '').replace(/^\/+|\/+$/g, '');
            if (dir) byKey.set(`${dir}\0${padId}`, c);
            if (!byId.has(padId)) byId.set(padId, c);
        }
        sourceIndexCache = { byKey, byId };
        return sourceIndexCache;
    };

    const resolveOffEntries = (card, parentDir) => {
        const textInfos = Array.isArray(card.textInfos) ? card.textInfos : [];
        const entries = [];
        const seen = new Set();

        const pushEntry = (rawId, rawSpeaker) => {
            if (rawId === undefined || rawId === null || rawId === '') return;
            const id = String(rawId).padStart(6, '0');
            const key = `${parentDir}\0${id}`;
            if (seen.has(key)) return;
            seen.add(key);
            entries.push({ id, speaker: rawSpeaker ? String(rawSpeaker) : '' });
        };

        if (textInfos.length > 0) {
            for (const t of textInfos) pushEntry(t?.textId, t?.speaker);
        } else if (Array.isArray(card.textIds) && card.textIds.length > 0) {
            for (const id of card.textIds) pushEntry(id, '');
        }
        return entries;
    };

    const buildCardsForMode = (mode) => {
        if (!sourceCard) return [];
        const parentDir = String(sourceCard.parentDir || '').replace(/^\/+|\/+$/g, '');
        const textInfos = Array.isArray(sourceCard.textInfos) ? sourceCard.textInfos : [];

        if (mode === 'off') {
            const entries = resolveOffEntries(sourceCard, parentDir);
            if (entries.length === 0) return [];

            const { byKey, byId } = getSourceIndex();
            return entries.map(({ id, speaker }) => {
                const hit = (parentDir && byKey.get(`${parentDir}\0${id}`)) || byId.get(id);
                const resolvedSpeaker = speaker || hit?.speaker || 'UNK';
                if (hit) {
                    return {
                        ...hit,
                        id,
                        parentDir: hit.parentDir || parentDir,
                        speaker: resolvedSpeaker,
                        speakers: [resolvedSpeaker],
                        textRank: 'off',
                        hasEmbeddedSpeakerLabel: false,
                    };
                }
                return {
                    id,
                    parentDir,
                    img: `scenes/${parentDir}/${id}/image.webp`,
                    startTime: sourceCard.startTime || '',
                    endTime: sourceCard.endTime || '',
                    text: '',
                    speaker: resolvedSpeaker,
                    speakers: [resolvedSpeaker],
                    textRank: 'off',
                    hasEmbeddedSpeakerLabel: false,
                };
            });
        }

        const speakers = Array.isArray(sourceCard.speakers) && sourceCard.speakers.length > 0
            ? sourceCard.speakers
            : ['UNK'];

        if (mode === 'mid') {
            const text = (typeof buildIntegratedCardText === 'function')
                ? buildIntegratedCardText(sourceCard, textInfos, speakers, 'mid')
                : (sourceCard.text || '');
            return [{
                ...sourceCard,
                text,
                speakers,
                textRank: 'low',
                hasEmbeddedSpeakerLabel: true,
            }];
        }

        const summary = sourceCard.rawSummary || sourceCard.summary || sourceCard.text || '';
        const text = (typeof buildIntegratedCardText === 'function')
            ? buildIntegratedCardText({ ...sourceCard, summary, isByAiSummary: true }, textInfos, speakers, mode)
            : summary;
        return [{
            ...sourceCard,
            text,
            speakers,
            textRank: 'high',
            hasEmbeddedSpeakerLabel: true,
        }];
    };

    const getSpeakersInCurrentCards = () => {
        const set = new Set();
        for (const c of currentCards) {
            const list = Array.isArray(c.speakers) ? c.speakers : (c.speaker ? [c.speaker] : ['UNK']);
            list.forEach(s => set.add(String(s || 'UNK')));
        }
        return Array.from(set);
    };

    const syncSpeakerPanel = () => {
        const panel = document.getElementById('inspect-speaker-panel');
        const btn = document.getElementById('inspect-speaker-btn');
        if (panel) panel.classList.toggle('open', speakerPanelOpen);
        if (!btn) return;
        const allSpeakers = getSpeakersInCurrentCards();
        if (allSpeakers.length === 0 || selectedSpeakers.size === allSpeakers.length) {
            btn.textContent = '全員';
        } else {
            btn.textContent = selectedSpeakers.size + '人';
        }
    };

    const renderSpeakerListDom = (speakers) => {
        const listEl = document.getElementById('inspect-speaker-list');
        if (!listEl) return;
        listEl.innerHTML = speakers.map(sp => {
            const checked = selectedSpeakers.has(sp) ? ' checked' : '';
            return `<label class="speaker-option"><input type="checkbox" value="${escapeHtml(sp)}"${checked} onchange="SourceInspectApp.onSpeakerChange(this.value, this.checked)"><span class="speaker-name">${escapeHtml(sp)}</span></label>`;
        }).join('');
    };

    const syncReverseButton = () => {
        const btn = document.querySelector('#inspect-footer [data-inspect-reverse]');
        if (!btn) return;
        btn.setAttribute('aria-pressed', reversed ? 'true' : 'false');
        btn.style.borderColor = reversed ? '#0084ff' : '#ddd';
        btn.style.background = reversed ? '#e7f3ff' : '#fff';
    };

    const ensureMountDom = () => {
        if (!document.getElementById('src-inspect-style')) {
            const link = document.createElement('link');
            link.id = 'src-inspect-style';
            link.rel = 'stylesheet';
            link.href = 'css/srcInspectCss.css';
            document.head.appendChild(link);
        }

        let overlay = document.getElementById('inspect-overlay');
        if (!overlay) {
            overlay = document.createElement('div');
            overlay.id = 'inspect-overlay';
            overlay.innerHTML = `
                <div id="inspect-dialog" role="dialog" aria-label="原文・構成カード表示">
                    <div id="inspect-cards-container" class="cols-1"></div>
                    <div id="inspect-footer">
                        <div class="inspect-toolbar-row">
                            <div class="footer-control-item">
                                <div class="col-control-box">
                                    <button type="button" class="col-btn" onclick="SourceInspectApp.changeCols(-1)">-</button>
                                    <button type="button" class="col-btn" onclick="SourceInspectApp.changeCols(1)">+</button>
                                </div>
                                <span class="control-label" id="inspect-cols-label">列数：1</span>
                            </div>
                            <div class="footer-control-item">
                                <button type="button" class="img-size-btn" data-inspect-img-scale-btn onclick="SourceInspectApp.cycleImgScale()">100%</button>
                                <span class="control-label">画像サイズ</span>
                            </div>
                            <div class="footer-control-item">
                                <button type="button" class="img-size-btn" data-inspect-text-scale-btn onclick="SourceInspectApp.cycleTextScale()">大</button>
                                <span class="control-label">文字サイズ</span>
                            </div>
                            <div class="footer-control-item">
                                <button type="button" class="img-size-btn" data-inspect-reverse aria-pressed="false" onclick="SourceInspectApp.toggleReverse()">↕️</button>
                                <span class="control-label">逆順</span>
                            </div>
                            <div class="footer-control-item speaker-filter-wrap">
                                <div id="inspect-speaker-panel" class="speaker-filter-panel">
                                    <div id="inspect-speaker-list" class="speaker-filter-list"></div>
                                    <div class="speaker-filter-footer">
                                        <button type="button" class="speaker-action-btn" onclick="SourceInspectApp.selectAllSpeakers()">全選択</button>
                                        <button type="button" class="speaker-action-btn" onclick="SourceInspectApp.clearAllSpeakers()">全解除</button>
                                    </div>
                                </div>
                                <button type="button" class="img-size-btn" id="inspect-speaker-btn" onclick="SourceInspectApp.toggleSpeakerPanel()">全員</button>
                                <span class="control-label">話者</span>
                            </div>
                        </div>
                        <div class="inspect-main-row">
                            <div class="footer-control-item speaker-filter-wrap merge-filter-wrap">
                                <div id="inspect-merge-panel" class="speaker-filter-panel">
                                    <div id="inspect-merge-list" class="speaker-filter-list"></div>
                                </div>
                                <button type="button" class="img-size-btn" id="inspect-merge-btn" onclick="SourceInspectApp.toggleMergePanel()">OFF</button>
                                <span class="control-label">集約</span>
                            </div>
                            <div class="footer-control-item">
                                <button type="button" class="img-size-btn" id="inspect-toolbar-btn" onclick="SourceInspectApp.toggleToolbar()">🔼</button>
                                <span class="control-label" id="inspect-toolbar-label">表示</span>
                            </div>
                            <div class="footer-control-item">
                                <button type="button" class="img-size-btn" onclick="SourceInspectApp.close()">✕</button>
                                <span class="control-label">閉じる</span>
                            </div>
                        </div>
                    </div>
                </div>
            `;
            document.body.appendChild(overlay);
            overlay.addEventListener('mousedown', (e) => {
                if (e.target === overlay) history.back();
            });
        }

        if (!imgScaleApp && typeof createImgScaleApp === 'function') {
            imgScaleApp = createImgScaleApp(STORAGE_PREFIX + 'img_scale', {
                targetSelector: '#inspect-cards-container',
                buttonSelector: '#inspect-footer [data-inspect-img-scale-btn]',
            });
            imgScaleApp.init();
        } else if (imgScaleApp) {
            imgScaleApp.apply(imgScaleApp.scale);
        }

        if (!textSizeApp && typeof createTextSizeApp === 'function') {
            textSizeApp = createTextSizeApp(STORAGE_PREFIX + 'text_scale', {
                defaultKey: 'lg',
                targetSelector: '#inspect-cards-container',
                buttonSelector: '#inspect-footer [data-inspect-text-scale-btn]',
            });
            textSizeApp.init();
        } else if (textSizeApp) {
            textSizeApp.apply(textSizeApp.key);
        }

        if (!toolbarApp && typeof createVisibilityToggleApp === 'function') {
            toolbarApp = createVisibilityToggleApp(null, {
                defaultOpen: false,
                persist: false,
                targetSelector: '#inspect-dialog',
                toggleClass: 'toolbar-open',
                buttonSelector: '#inspect-toolbar-btn',
                labelSelector: '#inspect-toolbar-label',
                openIcon: '🔽',
                closeIcon: '🔼',
                openText: '非表示',
                closeText: '表示',
                lockScrollMs: 0,
                onBeforeChange: (nextOpen) => {
                    if (!nextOpen) {
                        speakerPanelOpen = false;
                        syncSpeakerPanel();
                        mergeApp?.closePanel();
                    }
                },
            });
            toolbarApp.init();
        } else if (toolbarApp) {
            toolbarApp.sync();
        }

        if (!mergeApp && typeof createMergeApp === 'function') {
            mergeApp = createMergeApp(null, {
                persist: false, // カードごとの初期集約度を優先
                buttonSelector: '#inspect-merge-btn',
                panelSelector: '#inspect-merge-panel',
                listSelector: '#inspect-merge-list',
                radioName: 'inspect_merge_mode',
                onChange: () => {
                    if (isSyncingMode) return;
                    refreshView(true);
                },
            });
            mergeApp.init();
        } else if (mergeApp) {
            mergeApp.sync();
        }

        syncReverseButton();

        if (typeof layoutToolbarRowsByCount === 'function') {
            layoutToolbarRowsByCount(overlay.querySelector('.inspect-toolbar-row'), 4);
        }

        return overlay;
    };

    const refreshView = (resetSpeakers = false) => {
        const container = document.getElementById('inspect-cards-container');
        const colsLabel = document.getElementById('inspect-cols-label');
        if (!container || !sourceCard) return;

        const mode = mergeApp ? mergeApp.getMode() : 'off';
        currentCards = buildCardsForMode(mode);

        const speakers = getSpeakersInCurrentCards();
        if (resetSpeakers) {
            selectedSpeakers = new Set(speakers);
        } else {
            selectedSpeakers = new Set(speakers.filter(sp => selectedSpeakers.has(sp)));
        }

        renderSpeakerListDom(speakers);
        syncSpeakerPanel();

        const filtered = currentCards.filter(c => {
            const list = Array.isArray(c.speakers) ? c.speakers : (c.speaker ? [c.speaker] : ['UNK']);
            return list.some(s => selectedSpeakers.has(String(s || 'UNK')));
        });
        const list = reversed ? filtered.slice().reverse() : filtered;

        container.style.setProperty('--grid-cols', String(cols));
        container.classList.toggle('cols-1', cols === 1);
        if (colsLabel) colsLabel.textContent = '列数：' + cols;
        const totalShown = list.length;

        container.innerHTML = list.map((d, idx) => {
            const padId = String(d.id || '').padStart(6, '0');
            const sceneParam = d.parentDir ? 'scene=' + encodeURIComponent(d.parentDir) + '&' : '';
            const zoomUrl = 'html/zoom.html?' + sceneParam + 'id=' + encodeURIComponent(padId);
            const timeText = (d.startTime && d.endTime) ? `${d.startTime} - ${d.endTime}` : (d.startTime || d.endTime || d.time || '');
            const fallbackSpeaker = d.speakers?.[0] || d.speaker || '他';
            const textHtml = (typeof renderCardTextHtml === 'function')
                ? renderCardTextHtml(d.text || '', {
                    fallbackSpeaker,
                    hasEmbeddedSpeakerLabel: Boolean(d.hasEmbeddedSpeakerLabel),
                })
                : escapeHtml(d.hasEmbeddedSpeakerLabel ? (d.text || '') : `${normalizeSpeakerLabel(fallbackSpeaker)}: ${d.text || ''}`);
            const progressLabel = `${idx + 1}/${totalShown}`;
            return `
                <div class="card">
                    <a href="${escapeHtml(zoomUrl)}" class="img-link" onclick="return openZoomLink('${escapeJsString(zoomUrl)}');">
                        <img src="${escapeHtml(d.img || '')}" class="thumb" loading="lazy">
                    </a>
                    <div class="content">
                        <div class="timestamp-row">
                            <div class="timestamp">${escapeHtml(timeText)}</div>
                            <span class="card-progress">${escapeHtml(progressLabel)}</span>
                        </div>
                        <div class="text">${textHtml}</div>
                    </div>
                </div>
            `;
        }).join('');
    };

    return {
        ensureMountDom,
        isOpen: () => isOpen,
        open: function(card) {
            if (!card || (card.textRank !== 'high' && card.textRank !== 'low')) return;
            prevBodyOverflow = document.body.style.overflow;
            document.body.style.overflow = 'hidden';
            isOpen = true;
            document.body.classList.add('inspect-mode');

            sourceCard = card;
            sourceIndexCache = null;
            const savedCols = parseInt(localStorage.getItem(KEYS.cols) || '', 10);
            cols = Number.isFinite(savedCols) ? Math.min(Math.max(1, savedCols), 10) : 1;
            reversed = localStorage.getItem(KEYS.reverse) === 'true';

            ensureMountDom();
            syncReverseButton();

            isSyncingMode = true;
            try {
                mergeApp.setMode(getDefaultModeForRank(card.textRank), { source: 'inspect_open' });
            } finally {
                isSyncingMode = false;
            }
            refreshView(true);

            history.pushState({ mode: 'inspect' }, '');
        },
        close: function(fromPopstate = false) {
            if (!isOpen) return;
            isOpen = false;
            speakerPanelOpen = false;
            sourceIndexCache = null;
            if (prevBodyOverflow !== null) {
                document.body.style.overflow = prevBodyOverflow;
                prevBodyOverflow = null;
            } else {
                document.body.style.overflow = '';
            }
            syncSpeakerPanel();
            mergeApp?.closePanel();
            toolbarApp?.close();
            document.body.classList.remove('inspect-mode');
            if (!fromPopstate && history.state && history.state.mode === 'inspect') {
                history.back();
            }
        },
        changeCols: (delta) => {
            cols = Math.min(Math.max(1, cols + delta), 10);
            localStorage.setItem(KEYS.cols, String(cols));
            refreshView(false);
        },
        cycleImgScale: () => imgScaleApp?.cycle(),
        cycleTextScale: () => textSizeApp?.cycle(),
        toggleReverse: () => {
            reversed = !reversed;
            localStorage.setItem(KEYS.reverse, String(reversed));
            syncReverseButton();
            refreshView(false);
        },
        toggleToolbar: () => toolbarApp?.toggle(),
        toggleMergePanel: () => {
            speakerPanelOpen = false;
            syncSpeakerPanel();
            mergeApp?.togglePanel();
        },
        toggleSpeakerPanel: () => {
            mergeApp?.closePanel();
            speakerPanelOpen = !speakerPanelOpen;
            syncSpeakerPanel();
        },
        onSpeakerChange: (sp, checked) => {
            if (checked) selectedSpeakers.add(sp);
            else selectedSpeakers.delete(sp);
            syncSpeakerPanel();
            refreshView(false);
        },
        selectAllSpeakers: () => {
            selectedSpeakers = new Set(getSpeakersInCurrentCards());
            syncSpeakerPanel();
            refreshView(false);
        },
        clearAllSpeakers: () => {
            selectedSpeakers.clear();
            syncSpeakerPanel();
            refreshView(false);
        },
    };
})();