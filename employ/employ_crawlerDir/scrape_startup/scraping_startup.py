import json
import time
from dataclasses import dataclass
from pathlib import Path
from urllib.parse import urljoin
import httpx
from bs4 import BeautifulSoup


BASE_URL = "https://startup-db.com"
LIST_URL = "https://startup-db.com/companies"


@dataclass(frozen=True)
class StartupCompany:
    company_name: str
    url: str
    series: str
    capital_type: str
    listing_category: str
    exit_status: str
    status: str
    business_description: str


def clean_text(text: str | None) -> str:
    if not text:
        return ""
    return " ".join(text.split()).strip()


def fetch_html(client: httpx.Client, target_url: str) -> str | None:
    try:
        resp = client.get(target_url, follow_redirects=True)
        if resp.status_code != 200:
            print(f"[WARN] HTTP {resp.status_code}: {target_url}")
            return None
        content_type = resp.headers.get("content-type", "")
        if "text/html" not in content_type and resp.text.lstrip()[:1] != "<":
            return None
        return resp.text
    except Exception as e:
        print(f"[WARN] リクエスト失敗 ({target_url}): {e}")
        return None


def extract_field_by_label(soup: BeautifulSoup, target_labels: tuple[str, ...]) -> str:
    """dt/dd、th/td、または隣接要素からラベルに対応する値を抽出する"""
    for label_el in soup.find_all(["dt", "th"]):
        label_text = clean_text(label_el.get_text())
        if any(target in label_text for target in target_labels):
            sibling = label_el.find_next_sibling(["dd", "td"])
            if sibling:
                val = clean_text(sibling.get_text())
                if val:
                    return val

    for el in soup.find_all(["div", "span", "p", "li", "td", "th"]):
        el_text = clean_text(el.get_text())
        if el_text in target_labels:
            parent = el.parent
            if parent:
                for child in parent.find_all(recursive=False):
                    if child is el:
                        continue
                    val = clean_text(child.get_text())
                    if val and val != el_text:
                        return val
            next_el = el.find_next_sibling()
            if next_el:
                val = clean_text(next_el.get_text())
                if val and val != el_text:
                    return val

    return ""


def extract_company_urls(client: httpx.Client, max_pages: int) -> list[str]:
    """一覧ページから企業詳細ページのURLを収集する"""
    collected_urls: list[str] = []
    seen: set[str] = set()

    for page_num in range(1, max_pages + 1):
        target_url = f"{LIST_URL}?page={page_num}" if page_num > 1 else LIST_URL
        print(f"[INFO] 一覧ページ取得中 ({page_num}/{max_pages}): {target_url}")

        html = fetch_html(client, target_url)
        if not html:
            break

        soup = BeautifulSoup(html, "html.parser")
        new_count = 0

        for a_tag in soup.find_all("a", href=True):
            href = a_tag["href"].strip()
            if not href.startswith("/companies/"):
                continue

            slug = href[len("/companies/") :].strip("/")
            if not slug or "/" in slug or "?" in slug:
                continue

            full_url = urljoin(BASE_URL, f"/companies/{slug}")
            if full_url not in seen:
                seen.add(full_url)
                collected_urls.append(full_url)
                new_count += 1

        print(f"       新規URL取得数: {new_count}件 (累計: {len(collected_urls)}件)")
        if new_count == 0:
            break

        time.sleep(1.5)

    return collected_urls


def parse_company_detail(client: httpx.Client, detail_url: str) -> StartupCompany | None:
    """企業詳細ページから指定項目を抽出する"""
    html = fetch_html(client, detail_url)
    if not html:
        return None

    soup = BeautifulSoup(html, "html.parser")

    # 企業名
    h1 = soup.find("h1")
    company_name = clean_text(h1.get_text()) if h1 else ""
    if not company_name and soup.title and soup.title.string:
        raw_title = soup.title.string.strip()
        for sep in (" | ", "｜", " - "):
            if sep in raw_title:
                company_name = raw_title.split(sep)[0].strip()
                break
        if not company_name:
            company_name = raw_title

    # 企業URL（ラベル抽出 → 外部リンクから推定）
    official_url = extract_field_by_label(
        soup, ("URL", "Webサイト", "コーポレートサイト", "企業URL", "公式サイト")
    )
    if not official_url:
        for a_tag in soup.find_all("a", href=True):
            href = a_tag["href"].strip()
            if href.startswith(("http://", "https://")) and "startup-db.com" not in href:
                if not any(
                    domain in href
                    for domain in (
                        "twitter.com",
                        "x.com",
                        "facebook.com",
                        "linkedin.com",
                        "youtube.com",
                        "instagram.com",
                    )
                ):
                    official_url = href
                    break

    series = extract_field_by_label(soup, ("シリーズ", "ラウンド", "資金調達ラウンド"))
    capital_type = extract_field_by_label(soup, ("資本種別",))
    listing_category = extract_field_by_label(soup, ("上場区分",))
    exit_status = extract_field_by_label(soup, ("EXIT", "Exit", "イグジット"))
    status = extract_field_by_label(soup, ("ステータス", "企業ステータス"))
    business_description = extract_field_by_label(soup, ("事業内容", "事業概要"))

    if not business_description:
        meta_desc = soup.find("meta", attrs={"name": "description"})
        if meta_desc and meta_desc.get("content"):
            business_description = clean_text(str(meta_desc["content"]))

    return StartupCompany(
        company_name=company_name,
        url=official_url or detail_url,
        series=series,
        capital_type=capital_type,
        listing_category=listing_category,
        exit_status=exit_status,
        status=status,
        business_description=business_description,
    )


def run(max_pages: int = 2, output_filename: str = "companies.json") -> None:
    output_path = Path(__file__).resolve().parent / output_filename
    companies: list[StartupCompany] = []

    headers = {
        "User-Agent": "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36",
        "Accept-Language": "ja,en-US;q=0.9,en;q=0.8",
    }

    with httpx.Client(headers=headers, timeout=15.0) as client:
        company_urls = extract_company_urls(client, max_pages=max_pages)
        print(f"[INFO] 合計 {len(company_urls)} 社の詳細を取得します。")

        for idx, url in enumerate(company_urls, start=1):
            print(f"[{idx}/{len(company_urls)}] Fetching: {url}")
            company = parse_company_detail(client, url)
            if company is not None:
                companies.append(company)
            time.sleep(1.5)

    output_data = [
        {
            "企業名": c.company_name,
            "url": c.url,
            "シリーズ": c.series,
            "資本種別": c.capital_type,
            "上場区分": c.listing_category,
            "EXIT": c.exit_status,
            "ステータス": c.status,
            "事業内容": c.business_description,
        }
        for c in companies
    ]

    with open(output_path, "w", encoding="utf-8") as f:
        json.dump(output_data, f, ensure_ascii=False, indent=2)

    print(f"[DONE] {len(output_data)} 件を {output_path} に出力しました。")


if __name__ == "__main__":
    run(max_pages=2)