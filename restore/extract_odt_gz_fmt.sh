#!/usr/bin/env bash

### LABELING_SECTION_START
### LABELING_SECTION_END


### SETTING_SECTION_START
terminalDo=ON
openWhere=CW
terminalFocus=OFF
editExecute=ONCE
setVariableTypes="targetDir:STXT="
setVariableTypes="outDir:STXT="
setVariableTypes="tempDir:STXT="
setVariableTypes="progressDirName:STXT="
setVariableTypes="saveProgressDirName:STXT="
setVariableTypes="maxMibSize:NUM=!1..10000!1"
setVariableTypes="parallelJobs:NUM=!1..1000!1"
beforeCommand=
afterCommand=
execBeforeCtrlCmd=
execAfterCtrlCmd=
appIconPath=
scriptFileName=extract_odt_gz_fmt.sh
### SETTING_SECTION_END


### CMD_VARIABLE_SECTION_START
targetDir=/media/xbabu/video/ups_bk/bk
outDir=/home/xbabu/デスクトップ/rshare/restore_work/outtzodt_by_ups
tempDir=/home/xbabu/デスクトップ/rshare/restore_work/tmpgzodt_by_ups
progressDirName=progres__out_gz_odt_by_ups
saveProgressDirName=saveProgress__out_gz_odt_by_ups
maxMibSize=2
parallelJobs=6
resumeMode=ON
### CMD_VARIABLE_SECTION_END

### Please write bellow with shell script

set -u

scriptDir=$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)
progressDir="${scriptDir}/extrac_dot_gzDir/${progressDirName}"
saveProgressDir="${scriptDir}/extrac_dot_gzDir/${saveProgressDirName}"

# parallelJobs が未設定・空・0 なら CPU コア数（nproc）を自動使用し、1以上の整数ならその値を使用
configuredJobs="${parallelJobs:-0}"
if [[ "$configuredJobs" =~ ^[0-9]+$ ]] && (( configuredJobs > 0 )); then
  jobsCount="$configuredJobs"
else
  jobsCount=$(nproc 2>/dev/null || echo 4)
fi

resumeEnabled=0
case "${resumeMode:-ON}" in
  ON|on|true|TRUE|1|yes|YES)
    resumeEnabled=1
    ;;
esac

if [[ ! -d "$targetDir" ]]; then
  printf 'Target directory not found: %s\n' "$targetDir" >&2
  exit 1
fi

for cmd in unzip gzip tar python3 find sort xargs; do
  if ! command -v "$cmd" >/dev/null 2>&1; then
    printf 'Required command not found: %s\n' "$cmd" >&2
    exit 1
  fi
done

mkdir -p -- "$outDir" "$tempDir" "$progressDir" "$saveProgressDir" || {
  printf 'Could not create output, temporary, progress, or saveProgress directory.\n' >&2
  exit 1
}

outputDir=$(cd -- "$outDir" && pwd)
tmpDir=$(mktemp -d "${tempDir%/}/count_odt_gz.XXXXXX") || {
  printf 'Could not create temporary working directory under: %s\n' "$tempDir" >&2
  exit 1
}
savedMarkersDir="${tmpDir}/saved_markers"
seqLockDir="${tmpDir}/seq_lock.d"
seqCounterFile="${tmpDir}/seq_counter.txt"
mkdir -p -- "$savedMarkersDir"

monitor_pid=""
cleanup() {
  if [[ -n "${monitor_pid:-}" ]] && kill -0 "$monitor_pid" 2>/dev/null; then
    kill "$monitor_pid" 2>/dev/null || true
    wait "$monitor_pid" 2>/dev/null || true
  fi
  rm -rf -- "$tmpDir"
}
trap cleanup EXIT

# progressDir 内の「1から連続する最大番号」を取得（存在しなければ 0）
get_max_contiguous_progress_seq() {
  local n=1
  while [[ -f "${progressDir}/${n}" ]]; do
    ((n+=1))
  done
  printf '%s' "$((n - 1))"
}

# 指定番号以上の progress マーカーを削除
rollback_progress_from_seq() {
  local start_seq=$1
  (( start_seq < 1 )) && return 0

  local f base
  while IFS= read -r -d '' f; do
    base=$(basename -- "$f")
    if [[ "$base" =~ ^[0-9]+$ ]] && (( base >= start_seq )); then
      rm -f -- "$f" 2>/dev/null || true
    fi
  done < <(find "$progressDir" -maxdepth 1 -type f -print0)
}

# 指定番号以上の saveProgress 連番ファイルと、そこに記載された出力ファイル（outDir配下のみ）を削除
rollback_save_progress_from_seq() {
  local start_seq=$1
  (( start_seq < 1 )) && return 0

  local f base num saved_line
  while IFS= read -r -d '' f; do
    base=$(basename -- "$f")
    if [[ "$base" =~ ^([0-9]+)\.txt$ ]]; then
      num="${BASH_REMATCH[1]}"
      if (( num >= start_seq )); then
        while IFS= read -r saved_line || [[ -n "$saved_line" ]]; do
          [[ -z "$saved_line" ]] && continue
          case "$saved_line" in
            "${outputDir}/"*)
              rm -f -- "$saved_line" 2>/dev/null || true
              ;;
          esac
        done < "$f"
        rm -f -- "$f" 2>/dev/null || true
      fi
    fi
  done < <(find "$saveProgressDir" -maxdepth 1 -type f -name '*.txt' -print0)
}

resume_from=1
initial_save_seq=0

if (( resumeEnabled == 1 )); then
  max_contig=$(get_max_contiguous_progress_seq)
  if (( max_contig > 0 )); then
    resume_from=$(( max_contig - 20 ))
    if (( resume_from < 1 )); then
      resume_from=1
    fi
    rollback_progress_from_seq "$resume_from"
    rollback_save_progress_from_seq "$resume_from"
    initial_save_seq=$(( resume_from - 1 ))
    printf 'Resuming from index %d (max contiguous progress was %d, rolled back -20).\n' "$resume_from" "$max_contig"
  else
    rm -rf -- "${progressDir:?}/"* "${saveProgressDir:?}/"* 2>/dev/null || true
    resume_from=1
    initial_save_seq=0
  fi
else
  rm -rf -- "${progressDir:?}/"* "${saveProgressDir:?}/"* 2>/dev/null || true
  resume_from=1
  initial_save_seq=0
fi

printf '%s\n' "$initial_save_seq" > "$seqCounterFile"

mark_progress_done() {
  local idx=$1
  : > "${progressDir}/${idx}"
}

alloc_next_save_seq() {
  while ! mkdir -- "$seqLockDir" 2>/dev/null; do
    :
  done
  local cur next
  cur=$(cat -- "$seqCounterFile" 2>/dev/null || echo 0)
  next=$((cur + 1))
  printf '%s\n' "$next" > "$seqCounterFile"
  rmdir -- "$seqLockDir" 2>/dev/null || true
  printf '%s' "$next"
}

append_save_progress_path() {
  local seq_num=$1
  local saved_path=$2
  printf '%s\n' "$saved_path" >> "${saveProgressDir}/${seq_num}.txt"
}

record_saved() {
  local tag=$1
  local saved_path=${2:-}
  local seq_num=${3:-}
  : > "${savedMarkersDir}/${tag}_${BASHPID}_${RANDOM}_$$"
  if [[ -n "$seq_num" && -n "$saved_path" ]]; then
    append_save_progress_path "$seq_num" "$saved_path"
  fi
}

# 正常なZIP(ODT)か、または破損していても内部に content.xml / ODT署名を持つZIPかを判定
# 戻り値: 0=正常なODT/ZIP, 1=破損しているが救出価値のあるODT/ZIP, 2=対象外
check_odt_zip() {
  local f=$1
  local orig_name=${2:-$f}
  local entries

  # 1. 正常にZIP構造が読める場合
  if entries=$(unzip -Z1 "$f" 2>/dev/null); then
    if grep -qx 'content.xml' <<< "$entries"; then
      return 0
    fi
    if grep -qx 'mimetype' <<< "$entries"; then
      if unzip -p "$f" mimetype 2>/dev/null | grep -aq 'application/vnd.oasis.opendocument'; then
        return 0
      fi
    fi
    return 2
  fi

  # 2. 破損ZIPの場合：ローカルヘッダ(PK\x03\x04) / 中央ディレクトリ(PK\x01\x02) / 終端(PK\x05\x06) のいずれかが存在するか
  if grep -aq -e $'PK\x03\x04' -e $'PK\x01\x02' -e $'PK\x05\x06' -- "$f" 2>/dev/null; then
    # 2a. 無圧縮mimetype値やODT関連エントリ名・名前空間がバイナリ中に見える場合
    if grep -aq -e "application/vnd.oasis.opendocument" \
                -e "oasis.opendocument" \
                -e "content.xml" \
                -e "styles.xml" \
                -e "meta.xml" \
                -e "settings.xml" -- "$f" 2>/dev/null; then
      return 1
    fi
    # 2b. 内部エントリ名が圧縮・破損で見えなくても、元の拡張子が .odt の場合は救出対象にする
    if [[ "${orig_name,,}" == *.odt ]]; then
      return 1
    fi
  fi

  return 2
}

# ODT/ZIPをコピーし、破損している場合は zip -FF での修復版も試作する
save_odt_file() {
  local src=$1
  local base_dest=$2
  local status=$3
  local work_dir=$4
  local seq_num=$5
  local saved=0

  if (( status == 0 )); then
    local dest_valid="${base_dest}.odt"
    if cp -f -- "$src" "$dest_valid"; then
      record_saved "valid" "$dest_valid" "$seq_num"
      saved=1
    fi
  elif (( status == 1 )); then
    local dest_damaged="${base_dest}.damaged.odt"
    if cp -f -- "$src" "$dest_damaged"; then
      record_saved "damaged" "$dest_damaged" "$seq_num"
      saved=1
    fi
    if command -v zip >/dev/null 2>&1; then
      local fixed_tmp="${work_dir}/fixed_${BASHPID}_${RANDOM}.odt"
      rm -f -- "$fixed_tmp"
      local zip_cmd=(zip -FF "$src" --out "$fixed_tmp")
      if command -v timeout >/dev/null 2>&1; then
        zip_cmd=(timeout 30 "${zip_cmd[@]}")
      fi
      if yes | "${zip_cmd[@]}" >/dev/null 2>&1 && [[ -s "$fixed_tmp" ]]; then
        local dest_repaired="${base_dest}.repaired.odt"
        if cp -f -- "$fixed_tmp" "$dest_repaired"; then
          record_saved "repaired" "$dest_repaired" "$seq_num"
        fi
      fi
      rm -f -- "$fixed_tmp"
    fi
  fi

  return $(( saved == 1 ? 0 : 1 ))
}

# 生の content.xml 断片かどうかを判定
has_raw_content_xml() {
  local f=$1
  grep -aq -e "<office:document-content" -e 'xmlns:office="urn:oasis:names:tc:opendocument' -- "$f" 2>/dev/null
}

# 破損gzip（1f8b欠損・ヘッダ破損含む）を可能な限り展開する
recover_gzip_stream() {
  local src=$1
  local out=$2
  local allow_headerless=${3:-0}

  : > "$out"

  # 1. 通常のgzip展開（途中まででも出力があれば残る）
  gzip -dc -- "$src" > "$out" 2>/dev/null || true

  local out_size=0
  if [[ -f "$out" ]]; then
    out_size=$(wc -c < "$out" 2>/dev/null || echo 0)
  fi

  # 2. 出力が空、または極端に小さい場合はPythonでオフセット・ブロック探索してraw deflate展開を試みる
  if (( out_size < 64 )); then
    python3 -c '
import sys, zlib

src_path, out_path, allow_headerless_s = sys.argv[1], sys.argv[2], sys.argv[3]
allow_headerless = (allow_headerless_s == "1")

with open(src_path, "rb") as f:
    data = f.read()

n = len(data)
if n < 8:
    sys.exit(0)

best_res = b""

def looks_useful(buf):
    return len(buf) >= 128 and (
        b"PK\x03\x04" in buf
        or b"content.xml" in buf
        or b"oasis.opendocument" in buf
        or b"application/vnd.oasis.opendocument" in buf
        or b"<office:document-content" in buf
        or b"ustar" in buf
    )

def try_offset(off):
    global best_res
    try:
        d = zlib.decompressobj(-zlib.MAX_WBITS)
        res = d.decompress(data[off:])
        try:
            res += d.flush()
        except Exception:
            pass
        if len(res) > len(best_res):
            best_res = res
        if len(res) >= 256 and looks_useful(res):
            return True
    except Exception:
        pass
    return False

start_off = 0 if allow_headerless else 2
limit_a = min(n, 65536)
for off in range(start_off, limit_a):
    if try_offset(off):
        with open(out_path, "wb") as out_f:
            out_f.write(best_res)
        sys.exit(0)

for off in range(limit_a, n - 5):
    b0 = data[off]
    if b0 in (0x00, 0x01):
        blen = data[off + 1] | (data[off + 2] << 8)
        nlen = data[off + 3] | (data[off + 4] << 8)
        if blen > 0 and (blen ^ 0xFFFF) == nlen:
            if try_offset(off):
                break

if allow_headerless:
    if looks_useful(best_res):
        with open(out_path, "wb") as out_f:
            out_f.write(best_res)
elif len(best_res) > 64:
    with open(out_path, "wb") as out_f:
        out_f.write(best_res)
' "$src" "$out" "$allow_headerless" 2>/dev/null || true
  fi
}

make_safe_id() {
  local f=$1
  local parent base
  parent=$(basename -- "$(dirname -- "$f")")
  base=$(basename -- "$f")
  printf '%s_%s' "$parent" "$base" | sed 's/[^[:alnum:]._-]/_/g'
}

process_one_item() {
  local idx=$1
  local f=$2
  local work_dir
  work_dir=$(mktemp -d "${tmpDir}/task.XXXXXX") || return 1

  local safeId seq_num=""
  safeId=$(make_safe_id "$f")

  ensure_save_seq() {
    if [[ -z "$seq_num" ]]; then
      seq_num=$(alloc_next_save_seq)
    fi
  }

  # 1. ファイル自体が ODT/ZIP（正常または破損）の場合
  check_odt_zip "$f" "$f"
  local rc=$?
  if (( rc == 0 || rc == 1 )); then
    ensure_save_seq
    save_odt_file "$f" "${outputDir}/${safeId}.direct" "$rc" "$work_dir" "$seq_num"
    rm -rf -- "$work_dir"
    mark_progress_done "$idx"
    return 0
  fi

  # 2. gzipストリーム（マジックナンバー 1f8b あり、または 1f8b 欠損でも .gz / raw deflate で有用データが取れる場合）
  local magic is_gz_candidate=0 allow_headerless=0
  magic=$(od -An -tx1 -N2 -- "$f" 2>/dev/null | tr -d ' \n')
  if [[ "$magic" == "1f8b" ]]; then
    is_gz_candidate=1
    allow_headerless=0
  elif [[ "${f,,}" == *.gz ]]; then
    is_gz_candidate=1
    allow_headerless=1
  fi

  local expanded="${work_dir}/expanded.bin"
  if (( is_gz_candidate == 1 )); then
    recover_gzip_stream "$f" "$expanded" "$allow_headerless"
  else
    # 1f8b も .gz もない場合でも、ヘッダ欠損gzとしてraw deflate展開できるか軽く確認
    recover_gzip_stream "$f" "$expanded" 1
    if [[ -s "$expanded" ]]; then
      is_gz_candidate=1
      allow_headerless=1
    fi
  fi

  if (( is_gz_candidate == 1 )); then
    local gz_hit=0

    if [[ -s "$expanded" ]]; then
      # Case A: 展開された中身が ODT/ZIP（正常または破損）
      check_odt_zip "$expanded" "$f"
      local gz_rc=$?
      if (( gz_rc == 0 || gz_rc == 1 )); then
        ensure_save_seq
        save_odt_file "$expanded" "${outputDir}/${safeId}.gz" "$gz_rc" "$work_dir" "$seq_num"
        gz_hit=1

      # Case B: 展開された中身が tar アーカイブ
      elif tar --ignore-zeros -tf "$expanded" >/dev/null 2>&1 || head -c 512 "$expanded" | grep -aq "ustar"; then
        local extractWork="${work_dir}/tar_out"
        mkdir -p -- "$extractWork"
        tar --ignore-zeros -xf "$expanded" -C "$extractWork" 2>/dev/null || true

        local found_in_tar=0
        local t_idx=0
        while IFS= read -r -d '' inner_f; do
          check_odt_zip "$inner_f" "$inner_f"
          local in_rc=$?
          if (( in_rc == 0 || in_rc == 1 )); then
            ((t_idx+=1))
            found_in_tar=1
            ensure_save_seq
            local inner_base
            inner_base=$(basename -- "$inner_f" | sed 's/[^[:alnum:]._-]/_/g')
            save_odt_file "$inner_f" "${outputDir}/${safeId}.tgz_${t_idx}_${inner_base}" "$in_rc" "$work_dir" "$seq_num"
          elif has_raw_content_xml "$inner_f"; then
            ((t_idx+=1))
            found_in_tar=1
            ensure_save_seq
            local inner_base dest
            inner_base=$(basename -- "$inner_f" | sed 's/[^[:alnum:]._-]/_/g')
            dest="${outputDir}/${safeId}.tgz_${t_idx}_${inner_base}.fragment.xml"
            if cp -f -- "$inner_f" "$dest"; then
              record_saved "tgz_xml" "$dest" "$seq_num"
            fi
          fi
        done < <(find "$extractWork" -type f -print0)

        if (( found_in_tar == 1 )); then
          gz_hit=1
        fi

      # Case C: 展開された中身に生で content.xml の断片が含まれている場合
      elif has_raw_content_xml "$expanded"; then
        ensure_save_seq
        local dest="${outputDir}/${safeId}.gz.fragment.xml"
        if cp -f -- "$expanded" "$dest"; then
          record_saved "gz_xml" "$dest" "$seq_num"
        fi
        gz_hit=1
      fi
    fi

    # フォールバック: 展開自体が完全に失敗した場合でも、gzファイル内にODT/XML関連文字列が直接見えるなら保全
    if (( gz_hit == 0 )); then
      if grep -aq -e "content.xml" \
                  -e "oasis.opendocument" \
                  -e "application/vnd.oasis.opendocument" \
                  -e "<office:document-content" -- "$f" 2>/dev/null; then
        ensure_save_seq
        local raw_dest="${outputDir}/${safeId}.gz.raw_rescue"
        if cp -f -- "$f" "$raw_dest"; then
          record_saved "gz_raw" "$raw_dest" "$seq_num"
          gz_hit=1
        fi
      fi
    fi

    if (( gz_hit == 1 )); then
      cp -f -- "$f" "${outputDir}/${safeId}.orig.gz" 2>/dev/null || true
    fi

    rm -rf -- "$work_dir"
    mark_progress_done "$idx"
    return 0
  fi

  # 3. ファイル自体が生の content.xml 断片である場合
  if has_raw_content_xml "$f"; then
    ensure_save_seq
    local dest="${outputDir}/${safeId}.direct.fragment.xml"
    if cp -f -- "$f" "$dest"; then
      record_saved "xml" "$dest" "$seq_num"
    fi
  fi

  rm -rf -- "$work_dir"
  mark_progress_done "$idx"
}

export -f mark_progress_done alloc_next_save_seq append_save_progress_path \
           record_saved check_odt_zip save_odt_file has_raw_content_xml \
           recover_gzip_stream make_safe_id process_one_item
export outputDir tmpDir savedMarkersDir seqLockDir seqCounterFile progressDir saveProgressDir

printf 'Scanning target files...\r'
workItemsFile="${tmpDir}/work_items.tsv"
: > "$workItemsFile"

total=0
cur_idx=0
queued_count=0

while IFS= read -r -d '' f; do
  case "$f" in
    "$outputDir"/*|"$tempDir"/*|"$progressDir"/*|"$saveProgressDir"/*) continue ;;
  esac
  ((cur_idx+=1))
  total="$cur_idx"
  if (( cur_idx >= resume_from )); then
    printf '%s\t%s\n' "$cur_idx" "$f" >> "$workItemsFile"
    ((queued_count+=1))
  fi
done < <(find "$targetDir" -type f -size -"${maxMibSize}"M -print0 | sort -z)

print_progress_snapshot() {
  local done_count saved_count pct=0
  done_count=$(find "$progressDir" -maxdepth 1 -type f 2>/dev/null | wc -l)
  saved_count=$(find "$saveProgressDir" -maxdepth 1 -type f -name '*.txt' 2>/dev/null | wc -l)
  if (( total > 0 )); then
    pct=$(( done_count * 100 / total ))
  fi
  printf '\r\033[2K%d%% %d/%d 保存数:%d件' "$pct" "$done_count" "$total" "$saved_count"
}

if (( queued_count > 0 )); then
  print_progress_snapshot

  # 5秒ごとに進捗ディレクトリをカウントして表示
  (
    while true; do
      sleep 5
      print_progress_snapshot
    done
  ) &
  monitor_pid=$!

  awk -F '\t' 'NF >= 2 { idx=$1; sub(/^[^\t]*\t/, ""); printf "%s\0%s\0", idx, $0 }' "$workItemsFile" \
    | xargs -0 -n 2 -P "$jobsCount" bash -c 'process_one_item "$1" "$2"' _

  kill "$monitor_pid" 2>/dev/null || true
  wait "$monitor_pid" 2>/dev/null || true
  monitor_pid=""

  print_progress_snapshot
else
  print_progress_snapshot
fi

final_done=$(find "$progressDir" -maxdepth 1 -type f 2>/dev/null | wc -l)
final_saved=$(find "$saveProgressDir" -maxdepth 1 -type f -name '*.txt' 2>/dev/null | wc -l)
final_valid=$(find "$savedMarkersDir" -maxdepth 1 -type f -name 'valid_*' 2>/dev/null | wc -l)
final_damaged=$(find "$savedMarkersDir" -maxdepth 1 -type f -name 'damaged_*' 2>/dev/null | wc -l)
final_repaired=$(find "$savedMarkersDir" -maxdepth 1 -type f -name 'repaired_*' 2>/dev/null | wc -l)
final_xml=$(find "$savedMarkersDir" -maxdepth 1 -type f -name '*xml_*' 2>/dev/null | wc -l)
final_gz_raw=$(find "$savedMarkersDir" -maxdepth 1 -type f -name 'gz_raw_*' 2>/dev/null | wc -l)

printf '\n\nResults\n'
printf 'Parallel workers used: %d\n' "$jobsCount"
printf 'Progress files recorded: %d / %d\n' "$final_done" "$total"
printf 'Saved valid ODTs: %d\n' "$final_valid"
printf 'Saved damaged ODTs: %d\n' "$final_damaged"
printf 'Saved repaired ODTs: %d\n' "$final_repaired"
printf 'Saved XML fragments: %d\n' "$final_xml"
printf 'Saved raw-rescued GZ files: %d\n' "$final_gz_raw"
printf 'Total saved items (including repaired/fragments): %d\n' "$final_saved"
printf 'Progress directory: %s\n' "$progressDir"
printf 'Save progress directory: %s\n' "$saveProgressDir"
printf 'Extracted ODT output directory: %s\n' "$outputDir"
