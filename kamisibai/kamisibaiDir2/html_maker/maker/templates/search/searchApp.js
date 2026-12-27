
    const SearchApp = (() => {
        let pendingNav = null;
        const saveSuggestHistory = (query) => {
            if (!query || query.length < 1) return;
            let suggestHistory = SuggestApp.getSuggestHistory();
            suggestHistory = [query, ...suggestHistory.filter(item => item !== query)];
            localStorage.setItem(SUGGEST_STORAGE_KEY, JSON.stringify(suggestHistory.slice(0, 50)));
        };

        return {
            currentQuery: '',
            currentPage: 1,

            ensureMountDom: function() {
                const overlay = document.getElementById('search-overlay');
                if (overlay && !overlay.querySelector('#search-dialog') && typeof searchHtml === 'string') {
                    overlay.innerHTML = searchHtml;
                }
                return overlay;
            },

            doSearch: function() {
                const input = document.getElementById('search-input');
                const q = input.value.trim();
                if (!q) return;
                input.blur();
                saveSuggestHistory(q);
                history.replaceState({ mode: 'search_res', query: q }, "");
                SearchApp.renderSearch(q, 1);
            },
            applySuggest: function(word) {
                const input = document.getElementById('search-input');
                input.value = word;
                SearchApp.doSearch();
            },
            enterSearchMode: function() {
                if (document.body.classList.contains('typing-mode')) return;
                const curScrollY = window.scrollY;
                ScrollService.lastScrollY = curScrollY;
                ScrollService.setScrollPosiToSStorage(curScrollY);
                document.body.classList.add('typing-mode');
                history.pushState({ mode: 'typing' }, "");
                SuggestApp.updateSuggest();
                const input = document.getElementById('search-input');
                if (input) {
                    requestAnimationFrame(() => input.focus());
                }
            },
            exitSearchMode: function() {
                document.body.classList.remove('typing-mode');
                const container = document.querySelector('.container');
                if (container) {
                    container.style.visibility = 'visible';
                    container.style.position = 'static';
                }
                const overlay = document.getElementById('search-overlay');
                if (overlay) overlay.style.display = 'none';

                document.body.style.overflow = 'auto';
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
                this.currentQuery = query;
                this.currentPage = page;

                const overlay = this.ensureMountDom();
                const data = PageApp.getData();
                if (!overlay || data.length === 0) return;

                const container = document.getElementById('search-results-container');
                const resCount = document.getElementById('search-res-count');
                const paginationBox = document.getElementById('search-pagination-box');
                if (!container || !resCount || !paginationBox) return;

                SearchColApp.applyCols(SearchColApp.cols || 2);

                const hits = data.filter(d => String(d.text || '').toLowerCase().includes(query.toLowerCase()));
                const perPage = 15;
                const totalSearchPages = Math.ceil(hits.length / perPage);
                const startIdx = (page - 1) * perPage;
                const pagedHits = hits.slice(startIdx, startIdx + perPage);

                resCount.innerText = '「' + query + '」の検索結果: ' + hits.length + '件';
                const regex = new RegExp('(' + escapeRegExp(query) + ')', 'gi');
                container.innerHTML = pagedHits.map(d => {
                    const hText = escapeHtml(d.text || '').replace(regex, '<b style="color:#0084ff">$1</b>');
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
                    const safeQ = query.replace(/\\/g, '\\\\').replace(/'/g, "\\'");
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

                overlay.style.display = 'flex';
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
        };
    })();