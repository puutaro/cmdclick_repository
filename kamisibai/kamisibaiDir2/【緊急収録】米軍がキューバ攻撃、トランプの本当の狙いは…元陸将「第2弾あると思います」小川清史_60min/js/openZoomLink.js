
const isDesktopOS = () => {
    const uaData = navigator.userAgentData;
    const platform = (uaData && typeof uaData.platform === 'string')
        ? uaData.platform
        : (navigator.platform || '');
    const ua = navigator.userAgent || '';

    // Android / iOS はスマホ・タブレット扱い（iPadOS の "MacIntel" + touch も除外）
    if (/android|iphone|ipad|ipod/i.test(ua)) return false;
    if (/mac/i.test(platform) && navigator.maxTouchPoints > 1) return false;

    return /win|mac|linux/i.test(platform) || /windows|macintosh|linux/i.test(ua);
};

const openZoomLink = (url) => {
    if (isDesktopOS()) {
        window.open(url, '_blank');
        return false;
    }
    return true; // スマホ・タブレットは同一タブ遷移
};
