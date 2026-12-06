ls -ul -t | sed -e 's/a/bb/g' | head -n 10
と
ls -ul -t | tee step1.txt | sed -e 's/a/bb/g' | tee step2.txt | head -n 10

val="$(ls -ul -t; echo x)"

# echo ではなく printf '%s' を使うことで、バックスラッシュや「-n」をそのまま安全に流す
val="$(printf '%s' "${val%x}" | sed -e 's/a/bb/g'; echo x)"
val="$(printf '%s' "${val%x}" | head -n 10; echo x)"

# 最後も printf で出力する（パイプ版の末尾改行の状態を完全に再現）
printf '%s' "${val%x}"



package main


import (
	"io"
	"os"
	"os/exec"
)

func main() {
	// 1. 各ファイルの準備
	f1, err := os.Create("step1.txt")
	if err != nil {
		panic(err)
	}
	defer f1.Close()

	f2, err := os.Create("step2.txt")
	if err != nil {
		panic(err)
	}
	defer f2.Close()

	// 2. 外部コマンドの定義
	cmdLs := exec.Command("ls", "-ul", "-t")
	cmdSed := exec.Command("sed", "-e", "s/a/bb/g")
	cmdHead := exec.Command("head", "-n", "10")

	// 3. パイプとファイルの分配設定（ここが tee の代わり）
	
	// ls の出力を受けるパイプを作成
	lsOut, _ := cmdLs.StdoutPipe()
	// lsOut のデータを「f1(ファイル)」と「cmdSedの標準入力」の両方に同時に流す
	sedIn, _ := cmdSed.StdinPipe()
	go func() {
		defer sedIn.Close()
		io.Copy(io.MultiWriter(f1, sedIn), lsOut)
	}()

	// sed の出力を受けるパイプを作成
	sedOut, _ := cmdSed.StdoutPipe()
	// sedOut のデータを「f2(ファイル)」と「cmdHeadの標準入力」の両方に同時に流す
	headIn, _ := cmdHead.StdinPipe()
	go func() {
		defer headIn.Close()
		io.Copy(io.MultiWriter(f2, headIn), sedOut)
	}()

	// head の最終出力は、このGoプログラムの標準出力（画面）にそのまま流す
	cmdHead.Stdout = os.Stdout

	// 4. すべてのコマンドを同時に起動して待機
	_ = cmdLs.Start()
	_ = cmdSed.Start()
	_ = cmdHead.Start()

	// 完了を待つ（逆順または適切にWait）
	_ = cmdLs.Wait()
	_ = cmdSed.Wait()
	_ = cmdHead.Wait()
}