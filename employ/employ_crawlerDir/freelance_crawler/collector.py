import time
from dataclasses import dataclass
from urllib.parse import urlparse
from ddgs import DDGS
from judge.config import CrawlerConfig


@dataclass(frozen=True)
class CandidateSite:
    domain: str
    base_url: str
    initial_url: str
    initial_title: str


def is_excluded_domain(domain: str, fragments: tuple[str, ...]) -> bool:
    lower_domain = domain.lower()
    return any(frag in lower_domain for frag in fragments)


def normalize_base_url(url: str) -> tuple[str, str]:
    parsed = urlparse(url)
    scheme = parsed.scheme if parsed.scheme in ("http", "https") else "https"
    netloc = parsed.netloc.lower()
    if netloc.startswith("www."):
        clean_domain = netloc[4:]
    else:
        clean_domain = netloc
    return clean_domain, f"{scheme}://{netloc}"


def collect_candidates(config: CrawlerConfig) -> list[CandidateSite]:
    seen_domains: set[str] = set()
    candidates: list[CandidateSite] = []

    with DDGS() as ddgs:
        for query in config.search_queries:
            try:
                results = ddgs.text(
                    query,
                    region="jp-jp",
                    max_results=config.max_results_per_query,
                )
            except Exception as e:
                print(f"[WARN] Search failed for '{query}': {e}")
                continue

            for item in results:
                href = item.get("href", "").strip()
                title = item.get("title", "").strip()
                if not href:
                    continue

                domain, base_url = normalize_base_url(href)
                if not domain or domain in seen_domains:
                    continue
                if is_excluded_domain(domain, config.excluded_domain_fragments):
                    continue

                seen_domains.add(domain)
                candidates.append(
                    CandidateSite(
                        domain=domain,
                        base_url=base_url,
                        initial_url=href,
                        initial_title=title,
                    )
                )
            time.sleep(config.sleep_seconds)

    return candidates