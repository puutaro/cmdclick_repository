
const FORMAT_CARD_TEXT_STYLE_ID = 'format-card-text-style';
const FORMAT_CARD_TEXT_CSS_HREF = 'css/formatCardTextCss.css';

const ensureFormatCardTextCssMounted = () => {
    if (typeof document === 'undefined' || !document.head) return null;
    let link = document.getElementById(FORMAT_CARD_TEXT_STYLE_ID);
    if (!link) {
        link = document.createElement('link');
        link.id = FORMAT_CARD_TEXT_STYLE_ID;
        link.rel = 'stylesheet';
        link.href = FORMAT_CARD_TEXT_CSS_HREF;
        document.head.appendChild(link);
    }
    return link;
};

const FormatCardTextApp = {
    ensureMount: ensureFormatCardTextCssMounted,
};

const normalizeSpeakerLabel = (raw) => {
    const s = String(raw ?? '').trim();
    if (!s || s.toLowerCase() === 'other' || s.toUpperCase() === 'UNK') {
        return '他';
    }
    return s;
};

const splitSpeakerHeader = (line) => {
    const trimmed = String(line ?? '');
    const m = trimmed.match(/^([^:\n：]{1,32})[:：]\s*(.*)$/);
    if (!m) return null;

    const rawHeader = m[1].trim();
    const rest = m[2] ?? '';
    if (rawHeader.includes('/')) {
        const labels = rawHeader
            .split('/')
            .map(part => normalizeSpeakerLabel(part))
            .filter(Boolean);
        return {
            isGroupHeader: true,
            speaker: labels.join('/'),
            text: rest,
        };
    }

    return {
        isGroupHeader: false,
        speaker: normalizeSpeakerLabel(rawHeader),
        text: rest,
    };
};

const escapeAndHighlight = (text, highlightRegex) => {
    const raw = String(text ?? '');
    if (!highlightRegex) return escapeHtml(raw);

    const flags = highlightRegex.flags.includes('g')
        ? highlightRegex.flags
        : highlightRegex.flags + 'g';
    const re = new RegExp(highlightRegex.source, flags);

    let out = '';
    let lastIndex = 0;
    for (const match of raw.matchAll(re)) {
        const idx = match.index ?? 0;
        out += escapeHtml(raw.slice(lastIndex, idx));
        out += '<b style="color:#0084ff">' + escapeHtml(match[0]) + '</b>';
        lastIndex = idx + match[0].length;
    }
    out += escapeHtml(raw.slice(lastIndex));
    return out;
};

const renderCardTextHtml = (text, options = {}) => {
    ensureFormatCardTextCssMounted();
    const {
        fallbackSpeaker = '',
        hasEmbeddedSpeakerLabel = false,
        highlightRegex = null,
    } = options;

    const normalized = String(text ?? '').replace(/\r\n?/g, '\n');
    const rawLines = normalized.split('\n');
    let activeSpeaker = fallbackSpeaker ? normalizeSpeakerLabel(fallbackSpeaker) : '';
    let lineIndex = 0;

    const rowsHtml = rawLines.map((line, idx) => {
        const parsed = hasEmbeddedSpeakerLabel ? splitSpeakerHeader(line) : null;
        const parity = (lineIndex++ % 2 === 0 ? 'odd' : 'even');

        if (parsed && parsed.isGroupHeader) {
            activeSpeaker = '';
            const content = parsed.text
                ? escapeAndHighlight(parsed.text, highlightRegex)
                : escapeAndHighlight(parsed.speaker, highlightRegex);
            return (
                '<div class="text-line-row text-line-row--plain" data-line-parity="' + parity + '">' +
                    '<span class="text-line-body text-line-group">' + content + '</span>' +
                '</div>'
            );
        }

        if (parsed) {
            activeSpeaker = parsed.speaker;
            return (
                '<div class="text-line-row" data-line-parity="' + parity + '">' +
                    '<span class="text-line-speaker">' + escapeHtml(activeSpeaker) + '</span>' +
                    '<span class="text-line-body">' + escapeAndHighlight(parsed.text, highlightRegex) + '</span>' +
                '</div>'
            );
        }

        if (activeSpeaker && idx === 0 && !hasEmbeddedSpeakerLabel) {
            return (
                '<div class="text-line-row" data-line-parity="' + parity + '">' +
                    '<span class="text-line-speaker">' + escapeHtml(activeSpeaker) + '</span>' +
                    '<span class="text-line-body">' + escapeAndHighlight(line, highlightRegex) + '</span>' +
                '</div>'
            );
        }

        if (activeSpeaker) {
            return (
                '<div class="text-line-row text-line-row--cont" data-line-parity="' + parity + '">' +
                    '<span class="text-line-speaker" aria-hidden="true"></span>' +
                    '<span class="text-line-body">' + escapeAndHighlight(line, highlightRegex) + '</span>' +
                '</div>'
            );
        }

        return (
            '<div class="text-line-row text-line-row--plain" data-line-parity="' + parity + '">' +
                '<span class="text-line-body">' + escapeAndHighlight(line, highlightRegex) + '</span>' +
            '</div>'
        );
    }).join('');

    return '<div class="text-lines">' + rowsHtml + '</div>';
};