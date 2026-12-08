#!/usr/bin/env bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes=
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=extract_all_files_from_odt.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
SRC_FILE=/home/xbabu/デスクトップ/rshare/作品復元/src/ryokuhaku_ima/6時空国入り編/3時空国入後編ロッサのバルトイワシ特別購入輸入1A06CA7C0_e7loa79o.odt
OUT_DIR=/home/xbabu/デスクトップ/rshare/作品復元/src/ryokuhaku_ima/6時空国入り編/tmp/out
### CMD_VARIABLE_SECTION_END


### Please write bellow with shell script

set -u

if [ ! -f "${SRC_FILE}" ]; then
  echo "エラー: SRC_FILE が見つかりません: ${SRC_FILE}" >&2
  exit 1
fi

RAW_DIR="${OUT_DIR}/_raw_parts"
SCAN_DIR="${RAW_DIR}/_deflate_scan"
TXT_DIR="${OUT_DIR}/_extracted_text"

rm -rf "${OUT_DIR}"
mkdir -p "${OUT_DIR}" "${RAW_DIR}" "${SCAN_DIR}" "${TXT_DIR}"

FILE_SIZE=$(stat -c%s "${SRC_FILE}" 2>/dev/null || wc -c < "${SRC_FILE}")
echo "対象ファイル : ${SRC_FILE}"
echo "ファイルサイズ: ${FILE_SIZE} bytes"
echo "出力先       : ${OUT_DIR}"
echo "------------------------------------------------------------"

# 1. PK\x03\x04 オフセット一覧を抽出（grep -abo はバイトオフセットを出力）
PK_LIST=$(grep -abo $'PK\x03\x04' "${SRC_FILE}" | cut -d: -f1)

if [ -z "${PK_LIST}" ]; then
  echo "PK\\x03\\x04 ヘッダが見つかりませんでした。"
else
  idx=0
  for off in ${PK_LIST}; do
    meta=$(python3 -c '
import struct, sys
path, off = sys.argv[1], int(sys.argv[2])
with open(path, "rb") as f:
    f.seek(off)
    hdr = f.read(30)
if len(hdr) < 30:
    print("0|0|0|0|invalid")
    sys.exit(0)
_, ver, flags, method, _, _, crc32_v, comp_sz, uncomp_sz, fn_len, ex_len = struct.unpack("<4sHHHHHIIIHH", hdr)
f.seek(off + 30)
raw_name = f.read(fn_len)
try:
    name = raw_name.decode("utf-8")
except Exception:
    name = raw_name.decode("cp932", errors="replace")
safe_name = name.replace("\\", "/").lstrip("/").replace("..", "_")
if not safe_name:
    safe_name = f"entry_{idx}.bin"
print(f"{method}|{comp_sz}|{30 + fn_len + ex_len}|{safe_name}|ok")
' "${SRC_FILE}" "${off}")

    IFS='|' read -r method comp_sz hdr_total safe_name status <<EOF
${meta}
EOF

    payload_off=$((off + hdr_total))
    printf "[#%02d] off=%d (0x%x) | method=%s | comp_size=%s | name=%s\n" \
      "${idx}" "${off}" "${off}" "${method}" "${comp_sz}" "${safe_name}"

    if [ "${status}" = "ok" ] && [ "${payload_off}" -le "${FILE_SIZE}" ]; then
      case "${safe_name}" in
        */)
          mkdir -p "${OUT_DIR}/${safe_name}"
          ;;
        *)
          target_path="${OUT_DIR}/${safe_name}"
          mkdir -p "$(dirname "${target_path}")"

          if [ "${comp_sz}" -gt 0 ] && [ $((payload_off + comp_sz)) -le "${FILE_SIZE}" ]; then
            dd if="${SRC_FILE}" of="${RAW_DIR}/entry_${idx}_payload.bin" bs=1 skip="${payload_off}" count="${comp_sz}" status=none
          else
            dd if="${SRC_FILE}" of="${RAW_DIR}/entry_${idx}_payload.bin" bs=1 skip="${payload_off}" status=none
          fi

          if [ "${method}" -eq 0 ]; then
            cp "${RAW_DIR}/entry_${idx}_payload.bin" "${target_path}"
            echo "     -> STORE 救出完了: ${target_path} ($(wc -c < "${target_path}") bytes)"
          elif [ "${method}" -eq 8 ]; then
            python3 -c '
import sys, zlib
in_p, out_p = sys.argv[1], sys.argv[2]
data = open(in_p, "rb").read()
d = zlib.decompressobj(-15)
out = b""
try:
    out = d.decompress(data) + d.flush()
    state = "complete"
except Exception as e:
    out = d.decompress(data)
    state = f"partial({e})"
open(out_p, "wb").write(out)
print(f"     -> DEFLATE [{state}]: {out_p} ({len(out)} bytes)")
' "${RAW_DIR}/entry_${idx}_payload.bin" "${target_path}"
          else
            cp "${RAW_DIR}/entry_${idx}_payload.bin" "${RAW_DIR}/entry_${idx}_method${method}.bin"
            echo "     -> 未対応方式(method=${method}): 生データを保存しました"
          fi
          ;;
      esac
    fi

    idx=$((idx + 1))
  done
fi

echo "------------------------------------------------------------"
echo "2. 全領域から raw DEFLATE ブロックを追加走査中..."
python3 -c '
import os, sys, zlib

src_path, scan_dir = sys.argv[1], sys.argv[2]
data = open(src_path, "rb").read()
n = len(data)
i = 0
found = 0

while i < n - 1:
    if (data[i] & 0x07) in (0, 1, 2, 3, 4, 5):
        d = zlib.decompressobj(-15)
        try:
            out = d.decompress(data[i:]) + d.flush()
            consumed = n - i - len(d.unused_data)
        except Exception:
            out = b""
            consumed = 0

        if len(out) >= 128 and consumed > 0:
            found += 1
            fname = f"scan_{found:03d}_off{i}_in{consumed}_out{len(out)}.bin"
            open(os.path.join(scan_dir, fname), "wb").write(out)
            print(f"  [SCAN #{found:02d}] off={i} (0x{i:x}) -> in={consumed}B, out={len(out)}B")
            i += max(1, consumed)
            continue
    i += 1

print(f"追加 DEFLATE 救出数: {found} 件")
' "${SRC_FILE}" "${SCAN_DIR}"

echo "------------------------------------------------------------"
echo "3. 16KB ブロックごとのバイト分布（サイズ内訳の確認用）"
python3 -c '
import sys
data = open(sys.argv[1], "rb").read()
n = len(data)
step = 16384
for start in range(0, n, step):
    blk = data[start:start+step]
    nz = len(blk) - blk.count(b"\x00")
    textlike = sum(1 for b in blk if 32 <= b <= 126 or b >= 128)
    print(f"  [{start:6d}..{start+len(blk):6d}] len={len(blk):5d} | nonzero={nz:5d} | textlike={textlike:5d} | head={blk[:16].hex()}")
' "${SRC_FILE}"

echo "------------------------------------------------------------"
echo "4. 抽出済みファイル・走査データからテキストを抜き出し中..."

find "${OUT_DIR}" -maxdepth 5 -type f ! -path "${RAW_DIR}/*" ! -path "${TXT_DIR}/*" -o -path "${SCAN_DIR}/*" | sort | while read -r fpath; do
  [ -f "${fpath}" ] || continue
  rel_name=$(echo "${fpath#${OUT_DIR}/}" | tr '/' '_')
  out_txt="${TXT_DIR}/${rel_name}.txt"

  python3 -c '
import html, re, sys
p = sys.argv[1]
raw = open(p, "rb").read().decode("utf-8", errors="ignore")
txt = re.sub(r"<[^>]+>", "\n", raw)
txt = html.unescape(txt)
lines = [ln.strip() for ln in txt.splitlines() if len(ln.strip()) >= 2]
sys.stdout.write("\n".join(lines))
' "${fpath}" > "${out_txt}"

  txt_bytes=$(wc -c < "${out_txt}")
  if [ "${txt_bytes}" -gt 0 ]; then
    echo "  テキスト出力: ${out_txt} (${txt_bytes} bytes)"
  else
    rm -f "${out_txt}"
  fi
done

echo "------------------------------------------------------------"
echo "5. 全体からの可読文字列スキャン（余剰データ・末尾確認用）"
strings -e l -n 6 "${SRC_FILE}" > "${RAW_DIR}/strings_utf16le.txt" 2>/dev/null || true
strings -n 6 "${SRC_FILE}" > "${RAW_DIR}/strings_ascii_utf8.txt" 2>/dev/null || true
echo "  文字列ダンプ: ${RAW_DIR}/strings_ascii_utf8.txt ($(wc -l < "${RAW_DIR}/strings_ascii_utf8.txt") lines)"
echo "完了しました。"
