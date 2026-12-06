#!/usr/bin/env

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=NO
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=edit_odt.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

# 引数チェック
if [ $# -lt 2 ]; then
    echo "使い方: $0 <正常なcontent.xmlのパス> <出力先のODTファイル名>"
    exit 1
fi

CONTENT_XML=$(realpath "$1")
OUTPUT_ODT=$(realpath "$2")

if [ ! -f "$CONTENT_XML" ]; then
    echo "エラー: $CONTENT_XML が見つかりません。"
    exit 1
fi

# 一時作業用ディレクトリ作成（終了時に自動削除）
WORK_DIR=$(mktemp -d)
trap 'rm -rf "$WORK_DIR"' EXIT

# 1. 正常な content.xml をコピー
cp "$CONTENT_XML" "$WORK_DIR/content.xml"

# 2. 必須の mimetype を生成（改行なしである必要があるため printf を使用）
printf "application/vnd.oasis.opendocument.text" > "$WORK_DIR/mimetype"

# 3. 最小限の styles.xml を生成
cat << 'EOF' > "$WORK_DIR/styles.xml"
<?xml version="1.0" encoding="UTF-8"?>
<office:document-styles xmlns:office="urn:oasis:names:tc:opendocument:xmlns:office:1.0" xmlns:style="urn:oasis:names:tc:opendocument:xmlns:style:1.0" xmlns:fo="urn:oasis:names:tc:opendocument:xmlns:xsl-fo-compatible:1.0" office:version="1.3">
  <office:styles>
    <style:default-style style:family="paragraph">
      <style:text-properties fo:font-size="12pt"/>
    </style:default-style>
    <style:style style:name="Standard" style:family="paragraph" style:class="text"/>
  </office:styles>
</office:document-styles>
EOF

# 4. 必須の META-INF/manifest.xml を生成
mkdir -p "$WORK_DIR/META-INF"
cat << 'EOF' > "$WORK_DIR/META-INF/manifest.xml"
<?xml version="1.0" encoding="UTF-8"?>
<manifest:manifest xmlns:manifest="urn:oasis:names:tc:opendocument:xmlns:manifest:1.0" manifest:version="1.3">
  <manifest:file-entry manifest:full-path="/" manifest:version="1.3" manifest:media-type="application/vnd.oasis.opendocument.text"/>
  <manifest:file-entry manifest:full-path="content.xml" manifest:media-type="text/xml"/>
  <manifest:file-entry manifest:full-path="styles.xml" manifest:media-type="text/xml"/>
</manifest:manifest>
EOF

# 5. 既存の出力ファイルがあれば削除し、ODT仕様通りに再圧縮
rm -f "$OUTPUT_ODT"
cd "$WORK_DIR" || exit 1
zip -0 -X -q "$OUTPUT_ODT" mimetype
zip -r -q "$OUTPUT_ODT" content.xml styles.xml META-INF

echo "修復完了: $OUTPUT_ODT"
