import time
from dataclasses import dataclass
from urllib.parse import urljoin
import httpx
from bs4 import BeautifulSoup
from collector import CandidateSite
from judge.config import CrawlerConfig


@dataclass(frozen=True)
class MatchedCompany:
    company_name: str
    summary: str
    site_url: str


def extract_clean_text(html: str) -> tuple[str, str, str]:
    soup = BeautifulSoup(html, "html.parser")
    title = soup.title.string.strip() if soup.title and soup.title.string else ""

    meta_desc = ""
    desc_tag = soup.find("meta", attrs={"name": "description"})
    if desc_tag and desc_tag.get("content"):
        meta_desc = str(desc_tag["content"]).strip()

    for tag in soup(["script", "style", "noscript", "header", "footer", "nav"]):
        tag.decompose()

    raw_text = soup.get_text(separator=" ", strip=True)
    # 連続する空白を単一スペースに正規化
    clean_text = " ".join(raw_text.split())
    return title, meta_desc, clean_text


def extract_company_name(title: str, domain: str) -> str:
    separators = (" | ", "｜", " - ", "－", "：", ":")
    for sep in separators:
        if sep in title:
            parts = [p.strip() for p in title.split(sep) if p.strip()]
            # タイトル末尾または先頭に社名が入るケースが多い
            for part in reversed(parts):
                if "株式会社" in part or "合同会社" in part or len(part) <= 25:
                    return part
    return title if title else domain


def build_summary(meta_desc: str, body_text: str, contract_words: tuple[str, ...]) -> str:
    if meta_desc and len(meta_desc) >= 20:
        return meta_desc[:160]

    # 業務委託キーワード周辺のスニペットを抽出
    for word in contract_words:
        idx = body_text.find(word)
        if idx != -1:
            start = max(0, idx - 40)
            end = min(len(body_text), idx + 120)
            return body_text[start:end].strip()

    return body_text[:140].strip()


def evaluate_candidate(
    client: httpx.Client,
    candidate: CandidateSite,
    config: CrawlerConfig,
) -> MatchedCompany | None:
    urls_to_check: list[str] = [candidate.initial_url]
    for path in config.target_paths:
        full_url = urljoin(candidate.base_url, path)
        if full_url not in urls_to_check:
            urls_to_check.append(full_url)

    top_title = candidate.initial_title
    top_desc = ""

    for target_url in urls_to_check:
        try:
            resp = client.get(target_url, follow_redirects=True)
            if resp.status_code != 200:
                continue
            content_type = resp.headers.get("content-type", "")
            if "text/html" not in content_type:
                continue
        except Exception:
            continue

        title, meta_desc, body_text = extract_clean_text(resp.text)
        if target_url == candidate.base_url or target_url == f"{candidate.base_url}/":
            if title:
                top_title = title
            if meta_desc:
                top_desc = meta_desc

        # エージェントLPのノイズ除外
        noise_hits = sum(1 for w in config.agent_noise_keywords if w in body_text)
        if noise_hits >= 2:
            return None

        has_contract = any(w in body_text for w in config.contract_keywords)
        has_engineer = any(w in body_text for w in config.engineer_keywords)

        if has_contract and has_engineer:
            company_name = extract_company_name(top_title or title, candidate.domain)
            summary = build_summary(top_desc or meta_desc, body_text, config.contract_keywords)
            return MatchedCompany(
                company_name=company_name,
                summary=summary,
                site_url=target_url,
            )

        time.sleep(0.5)

    return None