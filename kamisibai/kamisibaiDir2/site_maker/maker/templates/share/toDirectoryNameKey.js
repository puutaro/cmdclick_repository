
const decodeURIComponentSafe = (value) => {
    try {
        return decodeURIComponent(value);
    } catch (_) {
        return value;
    }
};
const toDirectoryNameKey = (pathname = window.location.pathname) => {
    const rawPath = String(pathname ?? '').trim();
    if (!rawPath) return 'root';

    // クエリやハッシュが混ざった場合も除去し、末尾スラッシュを正規化
    const cleanPath = rawPath.split(/[?#]/)[0].replace(/\/+$/, '');
    if (!cleanPath) return 'root';

    // ファイル名が付いている場合は親ディレクトリへ寄せる（例: /a/b/index.html -> /a/b）
    const lastSegment = cleanPath.split('/').pop() || '';
    const parentPath = lastSegment.includes('.')
        ? cleanPath.slice(0, cleanPath.lastIndexOf('/'))
        : cleanPath;

    const segments = parentPath.split('/').filter(Boolean);
    const dirName = segments.length > 0 ? segments[segments.length - 1] : 'root';

    // localStorage キーとして扱いやすい文字へ正規化
    const safeName = decodeURIComponentSafe(dirName)
        .replace(/[^A-Za-z0-9_-]/g, '_')
        .replace(/^_+|_+$/g, '');

    return safeName || 'root';
};
