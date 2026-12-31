
const layoutToolbarRowsByCount = (container, maxPerRow = 4) => {
    if (!container) return;

    const items = Array.from(container.querySelectorAll(':scope > .footer-control-item, :scope > .toolbar-chunk-row > .footer-control-item'));
    if (items.length === 0) return;

    const rows = [];
    for (let i = 0; i < items.length; i += maxPerRow) {
        const row = document.createElement('div');
        row.className = 'toolbar-chunk-row';
        for (const item of items.slice(i, i + maxPerRow)) {
            row.appendChild(item);
        }
        rows.push(row);
    }

    container.replaceChildren(...rows);
};
