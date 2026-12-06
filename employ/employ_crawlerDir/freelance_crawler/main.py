import json
import time
from dataclasses import asdict
import httpx
from analyzer import MatchedCompany, evaluate_candidate
from collector import collect_candidates
from judge.config import CrawlerConfig


def run() -> None:
    config = CrawlerConfig()
    print("1. 企業候補ドメインを収集中...")
    candidates = collect_candidates(config)
    print(f"   収集した候補ドメイン数: {len(candidates)}件")

    # 候補リストの中間保存（手動でのホワイトリスト/ブラックリスト調整用）
    with open("candidates.json", "w", encoding="utf-8") as f:
        json.dump([asdict(c) for c in candidates], f, ensure_ascii=False, indent=2)

    print("2. 各サイトの業務委託エンジニア募集状況を調査中...")
    matched_companies: list[MatchedCompany] = []

    headers = {
        "User-Agent": "Mozilla/5.0 (X11; Linux x86_64) AppleWebKit/537.36 (KHTML, like Gecko) Chrome/131.0.0.0 Safari/537.36"
    }

    with httpx.Client(headers=headers, timeout=config.request_timeout) as client:
        for idx, candidate in enumerate(candidates, start=1):
            print(f"   [{idx}/{len(candidates)}] Checking: {candidate.domain}")
            result = evaluate_candidate(client, candidate, config)
            if result is not None:
                print(f"     -> HIT: {result.company_name} ({result.site_url})")
                matched_companies.append(result)
            time.sleep(config.sleep_seconds)

    output_data = [
        {
            "company_name": item.company_name,
            "summary": item.summary,
            "site_url": item.site_url,
        }
        for item in matched_companies
    ]

    with open("output.json", "w", encoding="utf-8") as f:
        json.dump(output_data, f, ensure_ascii=False, indent=2)

    print(f"3. 完了: {len(output_data)}件の企業を output.json に出力しました。")


if __name__ == "__main__":
    run()