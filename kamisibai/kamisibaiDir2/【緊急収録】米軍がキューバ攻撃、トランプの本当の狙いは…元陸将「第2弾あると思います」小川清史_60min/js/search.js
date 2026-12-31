// GENERATED FROM templates/search/search.html & searchApp.js - DO NOT EDIT
const searchHtml = "<div id=\"search-box\" data-suggest=\"0\" data-results=\"0\">\n    <input type=\"text\" id=\"search-input\" placeholder=\"検索ワードを入力して確定...\" autocomplete=\"off\">\n    <div id=\"suggest-list\"></div>\n    <div id=\"search-dialog\">\n        <div id=\"search-results-container\"></div>\n        <div id=\"search-footer-internal\">\n            <div class=\"search-toolbar-row\" aria-label=\"文字サイズ・話者設定\">\n                <div class=\"footer-control-item\" style=\"justify-content: space-between;\">\n                    <button type=\"button\" class=\"img-size-btn search-text-size-btn\" data-text-size-btn title=\"文字サイズを切り替え\" onclick=\"SearchTextSizeApp && SearchTextSizeApp.cycle()\">大↓</button>\n                    <span class=\"control-label\">文字サイズ</span>\n                </div>\n                <div class=\"footer-control-item speaker-filter-wrap\" data-speaker-filter-scope=\"search\" style=\"justify-content: space-between;\">\n                    <div id=\"search-speaker-filter-panel\" class=\"speaker-filter-panel\" role=\"dialog\" aria-label=\"検索話者フィルタ\">\n                        <div id=\"search-speaker-filter-list\" class=\"speaker-filter-list\"></div>\n                        <div class=\"speaker-filter-footer\">\n                            <button type=\"button\" class=\"speaker-action-btn\" onclick=\"SpeakerFilterApp.selectAll()\">全選択</button>\n                            <button type=\"button\" class=\"speaker-action-btn\" onclick=\"SpeakerFilterApp.clearAll()\">全解除</button>\n                        </div>\n                    </div>\n                    <button type=\"button\" class=\"img-size-btn search-speaker-filter-btn\" id=\"search-speaker-filter-btn\" aria-expanded=\"false\" title=\"話者で絞り込み\" onclick=\"SpeakerFilterApp.togglePanel('search')\">全員</button>\n                    <span class=\"control-label\">話者</span>\n                </div>\n            </div>\n            <div class=\"search-footer-summary\">\n                <div id=\"search-res-count\"></div>\n                <div class=\"footer-control-item\" style=\"justify-content: space-between;\">\n                    <div id=\"search-col-control-box\">\n                        <button onclick=\"SearchColApp.changeCols(-1)\" class=\"col-btn\" style=\"width: 30px; height: 30px; font-size: 1.2rem;\" title=\"列を減らす\">-</button>\n                        <button onclick=\"SearchColApp.changeCols(1)\" class=\"col-btn\" style=\"width: 30px; height: 30px; font-size: 1.2rem;\" title=\"列を増やす\">+</button>\n                    </div>\n                    <span class=\"control-label\">列数</span>\n                </div>\n                <div class=\"footer-control-item\" style=\"justify-content: space-between;\">\n                    <button type=\"button\" class=\"img-size-btn search-img-size-btn\" data-img-scale-btn title=\"画像サイズを切り替え\" onclick=\"SearchImgScaleApp && SearchImgScaleApp.cycle()\">100%</button>\n                    <span class=\"control-label\">画像サイズ</span>\n                </div>\n                <div class=\"footer-control-item\" style=\"justify-content: space-between;\">\n                    <button type=\"button\" class=\"img-size-btn\" id=\"search-extra-toolbar-toggle-btn\" aria-expanded=\"false\" title=\"文字サイズバーの表示切替\" onclick=\"SearchExtraToolbarApp.toggle()\">🔼</button>\n                    <span class=\"control-label\" id=\"search-extra-toolbar-toggle-label\">表示</span>\n                </div>\n            </div>\n            <div id=\"search-pagination-box\"></div>\n        </div>\n    </div>\n</div>";

let searchImgScaleInitialized = false;
let searchTextSizeInitialized = false;
let searchExtraToolbarInitialized = false;


const SUGGEST_STORAGE_KEY = (() => {
    const p = window.location.pathname;
    const base = p.substring(0, p.lastIndexOf('/'));
    return 'search_history_' + (base || 'root');
})();

const SearchExtraToolbarApp = createVisibilityToggleApp(
    null,
    {
        defaultOpen: false,
        persist: false,
        targetSelector: '#search-dialog',
        toggleClass: 'extra-toolbar-open',
        buttonSelector: '#search-extra-toolbar-toggle-btn',
        labelSelector: '#search-extra-toolbar-toggle-label',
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
const SearchApp = (() => {
    let pendingNav = null;
    const saveSuggestHistory = (query) => {
        if (!query || query.length < 1) return;
        let suggestHistory = SuggestApp.getSuggestHistory();
        suggestHistory = [query, ...suggestHistory.filter(item => item !== query)];
        localStorage.setItem(SUGGEST_STORAGE_KEY, JSON.stringify(suggestHistory.slice(0, 50)));
    };

    const setSuggestState = (hasSuggest) => {
        const box = document.getElementById('search-box');
        if (box) box.dataset.suggest = hasSuggest ? '1' : '0';
    };

    const setResultsState = (hasResults) => {
        const box = document.getElementById('search-box');
        if (box) box.dataset.results = hasResults ? '1' : '0';
    };

    return {
        currentQuery: '',
        currentPage: 1,

        isActive: function() {
            return document.body.classList.contains('typing-mode')
                || document.body.classList.contains('search-results-mode');
        },

        ensureMountDom: function() {
            const overlayBox = document.getElementById('overlay-box');
            if (!overlayBox) return null;

            if (!document.getElementById('search-style')) {
                const link = document.createElement('link');
                link.id = 'search-style';
                link.rel = 'stylesheet';
                link.href = 'css/searchCss.css';
                document.head.appendChild(link);
            }

            if (!overlayBox.querySelector('#search-dialog') && typeof searchHtml === 'string') {
                overlayBox.innerHTML = searchHtml.replace(/<style[\s\S]*?<\/style>/gi, '');
            }
            if (overlayBox.querySelector('#search-dialog')) {
                layoutToolbarRowsByCount(overlayBox.querySelector('.search-toolbar-row'), 4);
            }

            if (overlayBox.querySelector('#search-dialog') && typeof SearchImgScaleApp !== 'undefined' && SearchImgScaleApp) {
                if (!searchImgScaleInitialized) {
                    SearchImgScaleApp.init();
                    searchImgScaleInitialized = true;
                } else {
                    SearchImgScaleApp.apply(SearchImgScaleApp.scale);
                }
            }

            if (overlayBox.querySelector('#search-dialog') && typeof SearchTextSizeApp !== 'undefined' && SearchTextSizeApp) {
                if (!searchTextSizeInitialized) {
                    SearchTextSizeApp.init();
                    searchTextSizeInitialized = true;
                } else {
                    SearchTextSizeApp.apply(SearchTextSizeApp.key);
                }
            }
            if (overlayBox.querySelector('#search-dialog')) {
                if (!searchExtraToolbarInitialized) {
                    SearchExtraToolbarApp.init();
                    searchExtraToolbarInitialized = true;
                } else {
                    SearchExtraToolbarApp.sync();
                }
                if (typeof SpeakerFilterApp !== 'undefined' && typeof SpeakerFilterApp.syncTargets === 'function') {
                    SpeakerFilterApp.syncTargets();
                }
            }
            return overlayBox;
        },

        clearResults: function() {
            this.currentQuery = '';
            this.currentPage = 1;
            const container = document.getElementById('search-results-container');
            const resCount = document.getElementById('search-res-count');
            const paginationBox = document.getElementById('search-pagination-box');
            if (container) container.innerHTML = '';
            if (resCount) resCount.innerText = '';
            if (paginationBox) paginationBox.innerHTML = '';
            setResultsState(false);
        },

        doSearch: function() {
            const input = document.getElementById('search-input');
            const q = input ? input.value.trim() : '';
            if (!q) {
                this.clearResults();
                return;
            }
            saveSuggestHistory(q);
            SuggestApp.updateSuggest();
            history.replaceState({ mode: 'search_res', query: q }, "");
            this.renderSearch(q, 1);
        },

        applySuggest: function(word) {
            const input = document.getElementById('search-input');
            if (!input) return;
            input.value = word;
            this.doSearch();
        },

        enterSearchMode: function() {
            if (document.body.classList.contains('typing-mode')) return;
            SearchExtraToolbarApp.close();
            const curScrollY = window.scrollY;
            ScrollService.lastScrollY = curScrollY;
            ScrollService.setScrollPosiToSStorage(curScrollY);
            document.body.classList.remove('search-results-mode');
            document.body.classList.add('typing-mode');
            document.body.style.overflow = 'hidden';
            history.pushState({ mode: 'typing' }, "");
            SuggestApp.updateSuggest();
            const input = document.getElementById('search-input');
            const q = input ? input.value.trim() : '';
            if (q) {
                this.renderSearch(q, 1);
            } else {
                this.clearResults();
            }
            if (input) {
                requestAnimationFrame(() => input.focus());
            }
        },

        exitSearchMode: function() {
            if (typeof SpeakerFilterApp !== 'undefined' && typeof SpeakerFilterApp.closePanel === 'function') {
                SpeakerFilterApp.closePanel();
            }
            document.body.classList.remove('typing-mode', 'search-results-mode');
            this.clearResults();

            document.body.style.overflow = '';
            document.body.style.height = '';

            const input = document.getElementById('search-input');
            if (input) {
                input.value = '';
                input.blur();
                document.body.focus();
            }

            SuggestApp.updateSuggest();
        },

        renderSearch: function(query, page) {
            const q = String(query ?? '').trim();
            if (!q) {
                this.clearResults();
                return;
            }

            this.currentQuery = q;
            this.currentPage = page;

            const overlayBox = this.ensureMountDom();
            const data = PageApp.getData();
            if (!overlayBox || data.length === 0) return;

            const dialog = document.getElementById('search-dialog');
            const container = document.getElementById('search-results-container');
            const resCount = document.getElementById('search-res-count');
            const paginationBox = document.getElementById('search-pagination-box');
            if (!dialog || !container || !resCount || !paginationBox) return;

            SearchColApp.applyCols(SearchColApp.cols || 2);

            const hits = data.filter(d => String(d.text || '').toLowerCase().includes(q.toLowerCase()));
            const perPage = 15;
            const totalSearchPages = Math.ceil(hits.length / perPage);
            const startIdx = (page - 1) * perPage;
            const pagedHits = hits.slice(startIdx, startIdx + perPage);

            resCount.innerHTML =
                '<span class="search-res-num">' + escapeHtml(hits.length) + '件</span>' +
                '<span class="search-res-query">「' + escapeHtml(q) + '」の検索結果</span>';
            const regex = new RegExp('(' + escapeRegExp(q) + ')', 'gi');
            container.innerHTML = pagedHits.map(d => {
                const speakerLabel = (typeof SpeakerFilterApp !== 'undefined' && typeof SpeakerFilterApp.getDisplayLabel === 'function') ? SpeakerFilterApp.getDisplayLabel(d) : '';
                const hBody = escapeHtml(d.text || '').replace(regex, '<b style="color:#0084ff">$1</b>');
                const hText = speakerLabel ? `${escapeHtml(speakerLabel)}: ${hBody}` : hBody;
                const padId = String(d.id).padStart(6, '0');
                const domId = (d.parentDir ? d.parentDir + '-' : '') + padId;
                const targetPage = Number(d.page) || 1;
                const timeLabel = d.startTime || d.time || '';
                return (
                    '<div class="card" style="cursor:pointer" onclick="SearchApp.closeSearchBeforeNav(' + targetPage + ', \'#card-' + escapeHtml(domId) + '\')">' +
                        '<div class="img-link"><img src="' + escapeHtml(d.img || '') + '" class="thumb" loading="lazy"></div>' +
                        '<div class="content">' +
                            '<div class="timestamp">PAGE ' + targetPage + ' | ' + escapeHtml(timeLabel) + '</div>' +
                            '<div class="text">' + hText + '</div>' +
                        '</div>' +
                    '</div>'
                );
            }).join('');

            let sNav = '<div class="pagination">';
            const win = 3;
            const start = Math.max(1, page - win);
            const end = Math.min(totalSearchPages, page + win);

            if (totalSearchPages > 1) {
                const safeQ = q.replace(/\\/g, '\\\\').replace(/'/g, "\\'");
                if (start > 1) {
                    sNav += '<a onclick="SearchApp.renderSearch(\'' + safeQ + '\', 1)" class="page-link">1</a>';
                    if (start > 2) sNav += '<span class="dots">..</span>';
                }
                for (let i = start; i <= end; i++) {
                    const active = (i === page) ? 'active' : '';
                    sNav += '<a onclick="SearchApp.renderSearch(\'' + safeQ + '\', ' + i + ')" class="page-link ' + active + '">' + i + '</a>';
                }
                if (end < totalSearchPages) {
                    if (end < totalSearchPages - 1) sNav += '<span class="dots">..</span>';
                    sNav += '<a onclick="SearchApp.renderSearch(\'' + safeQ + '\', ' + totalSearchPages + ')" class="page-link">' + totalSearchPages + '</a>';
                }
            }
            sNav += '</div>';

            setResultsState(true);
            document.body.classList.remove('typing-mode');
            document.body.classList.add('search-results-mode');
            paginationBox.innerHTML = sNav;
            document.body.style.overflow = 'hidden';
            container.scrollTop = 0;
        },

        closeSearchBeforeNav: function(targetPage, hash) {
            pendingNav = { targetPage, hash };
            history.back();
        },
        consumePendingNav() {
            const nav = pendingNav;
            pendingNav = null;
            return nav;
        },

        bindInputEvents: function() {
            const searchInput = document.getElementById('search-input');
            if (!searchInput || searchInput.dataset.searchKeyBound === '1') return;
            searchInput.dataset.searchKeyBound = '1';

            searchInput.addEventListener('focus', SearchApp.enterSearchMode);
            searchInput.addEventListener('click', SearchApp.enterSearchMode);
            searchInput.addEventListener('input', () => {
                SuggestApp.updateSuggest();
                const q = searchInput.value.trim();
                if (!q) {
                    SearchApp.clearResults();
                    return;
                }
                SearchApp.renderSearch(q, 1);
            });
            searchInput.addEventListener('keydown', (e) => {
                if (e.isComposing || e.keyCode === 229) return;
                const keySignal = e.key;
                const suggestList = document.getElementById('suggest-list');
                const items = suggestList ? suggestList.getElementsByClassName('suggest-item') : [];
                const currentSuggestIndex = SuggestApp.currentSuggestIndex;

                if ((keySignal === 'ArrowDown' || keySignal === 'ArrowUp') && items.length > 0) {
                    e.preventDefault();
                    SuggestApp.currentSuggestIndex = (keySignal === 'ArrowDown')
                        ? (currentSuggestIndex + 1) % items.length
                        : (currentSuggestIndex - 1 + items.length) % items.length;
                    SuggestApp.updateSuggestSelection(items);
                    return;
                }

                if (keySignal === 'Enter') {
                    e.preventDefault();
                    if (currentSuggestIndex >= 0 && items[currentSuggestIndex]) {
                        SearchApp.applySuggest(items[currentSuggestIndex].innerText);
                    } else {
                        SearchApp.doSearch();
                    }
                }
            });
        },
        setSuggestState,
        setResultsState,
    };
})();

const SuggestApp = (() => {
    return {
        currentSuggestIndex: -1,

        getSuggestHistory: function() {
            try {
                const data = localStorage.getItem(SUGGEST_STORAGE_KEY);
                return data ? JSON.parse(data) : [];
            } catch (e) { return []; }
        },
        updateSuggest: function() {
            const input = document.getElementById('search-input');
            const suggestList = document.getElementById('suggest-list');
            if (!input || !suggestList) return;
            const query = input.value.trim().toLowerCase();
            const suggestHistory = SuggestApp.getSuggestHistory();
            const filtered = (query === "")
                ? suggestHistory.slice(0, 10)
                : suggestHistory.filter(item => item.toLowerCase().includes(query)).slice(0, 10);

            SuggestApp.currentSuggestIndex = -1;

            if (filtered.length > 0) {
                suggestList.innerHTML = filtered.map((item, idx) =>
                    '<div class="suggest-item" id="suggest-item-' + idx + '" ' +
                    'onmousedown="event.preventDefault(); event.stopPropagation(); SearchApp.applySuggest(\'' + item.replace(/\\/g, '\\\\').replace(/'/g, "\\'") + '\')" ' +
                    'onclick="event.stopPropagation()">' +
                    escapeHtml(item) +
                '</div>'
                ).join('');
                SearchApp.setSuggestState(true);
            } else {
                suggestList.innerHTML = '';
                SearchApp.setSuggestState(false);
            }
        },
        updateSuggestSelection: function(items) {
            for (let i = 0; i < items.length; i++) {
                if (i === SuggestApp.currentSuggestIndex) {
                    items[i].classList.add('selected');
                    document.getElementById('search-input').value = items[i].innerText;
                    continue;
                }
                items[i].classList.remove('selected');
            }
        },
    };
})();

const SearchColApp = (() => {
    const STORAGE_KEY = 'storyboard_search_grid_cols';
    return {
        cols: 2,
        init: function() {
            const saved = localStorage.getItem(STORAGE_KEY);
            if (saved) {
                this.cols = Math.max(2, parseInt(saved, 10) || 2);
            } else {
                this.cols = 2;
            }
            this.applyCols(this.cols);
        },
        changeCols: function(delta) {
            let newCols = this.cols + delta;
            if (newCols < 2) newCols = 2;
            if (newCols > 10) newCols = 10;
            this.cols = newCols;
            localStorage.setItem(STORAGE_KEY, this.cols);
            this.applyCols(this.cols);
        },
        applyCols: function(cols) {
            const container = document.getElementById('search-results-container');
            if (!container) return;
            container.style.setProperty('--grid-cols', cols);
        }
    };
})();
const SearchImgScaleApp = (() => {
    let instance = null;
    const getInstance = () => {
        if (!instance && typeof createImgScaleApp === 'function') {
            instance = createImgScaleApp('storyboard_search_img_scale', {
                targetSelector: '#search-box',
                buttonSelector: '#search-box [data-img-scale-btn]',
            });
        }
        return instance;
    };
    return {
        get scale() { return getInstance()?.scale ?? 1; },
        init() { return getInstance()?.init(); },
        cycle() { return getInstance()?.cycle(); },
        apply(s) { return getInstance()?.apply(s); },
    };
})();
const SearchTextSizeApp = (() => {
    let instance = null;
    const getInstance = () => {
        if (!instance && typeof createTextSizeApp === 'function') {
            instance = createTextSizeApp('storyboard_search_text_size', {
                defaultKey: 'lg',
                targetSelector: '#search-box',
                buttonSelector: '#search-box [data-text-size-btn]',
            });
        }
        return instance;
    };
    return {
        get key() { return getInstance()?.key ?? 'lg'; },
        init() { return getInstance()?.init(); },
        cycle() { return getInstance()?.cycle(); },
        apply(k) { return getInstance()?.apply(k); },
    };
})();

