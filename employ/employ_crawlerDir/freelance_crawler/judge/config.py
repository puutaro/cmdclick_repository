from dataclasses import dataclass


@dataclass(frozen=True)
class CrawlerConfig:
    search_queries: tuple[str, ...] = (
        "業務委託 募集 エンジニア 採用",
        "業務委託 募集 Go言語 エンジニア",
        "業務委託 Go言語 開発",
        "業務委託 Rust 開発",
        "業務委託 Python 開発",
        "業務委託 TypeScript 開発",
    )
    # 除外する求人媒体・エージェント・広告・SNS・大手プラットフォームのドメイン断片
    excluded_domain_fragments: tuple[str, ...] = (
        "bing.com/aclick",
        "googleadservices.com",
        "herp.careers",
        "itpropartners.com",
        "freelance-board.com",
        "tech.coconala.com",
        "tech-reach.jp",
        "freelance.adecco.co.jp",
        "gyou-ten.com",
        "airteams.net",
        "cmc-co.jp",
        "wantedly.com",
        "green-japan.com",
        "findy-code.io",
        "findy-freelance.com",
        "levtech.jp",
        "geechs-job.com",
        "midworks.jp",
        "pe-bank.jp",
        "crowdworks.jp",
        "lancers.jp",
        "indeed.com",
        "doda.jp",
        "rikunabi.com",
        "mynavi.jp",
        "en-japan.com",
        "type.jp",
        "bizreach.jp",
        "qiita.com",
        "zenn.dev",
        "note.com",
        "prtimes.jp",
        "wikipedia.org",
        "youtube.com",
        "x.com",
        "twitter.com",
        "facebook.com",
        "instagram.com",
        "linkedin.com",
        "github.com",
        "amazon.co.jp",
        "rakuten.co.jp",
        "google.com",
        "yahoo.co.jp",
    )
    # サイト内で優先的に探索するパス
    target_paths: tuple[str, ...] = (
        "",
        "/recruit",
        "/recruit/",
        "/careers",
        "/career",
        "/jobs",
        "/partner",
        "/partners",
        "/company",
        "/about",
    )
    # 業務委託募集と判定する必須キーワード群（いずれか1つ以上）
    contract_keywords: tuple[str, ...] = (
        "業務委託",
        # "フリーランス",
        "個人事業主",
        # "ビジネスパートナー",
        # "パートナー募集",
        # "協力会社",
        # "準委任",
    )
    # エンジニア職種と判定するキーワード群（いずれか1つ以上）
    engineer_keywords: tuple[str, ...] = (
        "エンジニア",
        "開発",
        "プログラマ",
        "インフラ",
        "アーキテクト",
        "バックエンド",
        "フロントエンド",
        "SRE",
    )
    # 人材紹介・エージェント・案件一覧ページを弾くための除外ワード
    agent_noise_keywords: tuple[str, ...] = (
        "案件一覧",
        "求人一覧",
        "件掲載",
        "一括応募",
        "案件紹介",
        "無料登録",
        "登録不要",
        "キャリアアドバイザー",
        "参画までの流れ",
        "高単価案件多数",
        "非公開案件",
        "エージェント",
    )
    max_results_per_query: int = 20
    request_timeout: float = 10.0
    sleep_seconds: float = 1.5