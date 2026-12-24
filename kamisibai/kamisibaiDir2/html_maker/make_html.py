from maker.exec_make_html import exec_make_html

def main():
    import argparse
    parser = argparse.ArgumentParser(description="カードデータからHTMLを生成します")
    parser.add_argument('--out', type=str, required=True, help='カードフォルダやinfo.jsonがある出力フォルダのパス')
    parser.add_argument('--page-size', type=int, required=True, help='page num by 1 page')
    args = parser.parse_args()
    exec_make_html(args.out, args.page_size)

if __name__ == "__main__":
    main()