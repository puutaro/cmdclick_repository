import sys
import time


class ConsoleProgressReporter:
    """コンソール上の経過時間表示・時刻整形を担当する"""

    def __init__(self, start_time):
        self.start_time = start_time

    def clear_screen(self):
        sys.stdout.write("\033[2J\033[H\n")

    def update_timer(self):
        """最上部に経過時間を固定表示する"""
        elapsed = time.time() - self.start_time
        sys.stdout.write("\033[s")
        sys.stdout.write("\033[1;1H")
        sys.stdout.write(f"\033[1;33m[ 累計経過時間: {elapsed:7.2f}s ]\033[0m")
        sys.stdout.write("\033[u")
        sys.stdout.flush()

    @staticmethod
    def format_timestamp(seconds):
        """秒数を MM:SS 形式に変換する"""
        m, s = divmod(int(seconds), 60)
        return f"{m:02d}:{s:02d}"