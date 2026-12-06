package main
import (
    "fmt"
    "bufio"
    "os"
    "strconv"
    )


func main(){
    // 自分の得意な言語で
    // Let's チャレンジ！！
    scanner := bufio.NewScanner(os.Stdin)
    kaban_daikin_str := ""
    for {
        is_first := scanner.Scan()
        if !is_first {
            continue
        }
        kaban_daikin_str = scanner.Text()
        break
    }
    kaban_daikin, daikin_err := strconv.Atoi(kaban_daikin_str)
    if daikin_err != nil {
        fmt.Printf("kabandaikin err %v\n", daikin_err)
        os.Exit(1)
    }
    kosuu_str := ""
    for {
        is_second := scanner.Scan()
        if !is_second {
           continue
        }
        kosuu_str = scanner.Text()
        break
    }
    kaban_kosuu, kosuu_err := strconv.Atoi(kosuu_str)
    if kosuu_err != nil {
        fmt.Printf("kosuu err %v\n", kosuu_err)
        os.Exit(1)
    }
    
    fmt.Printf("%d\n", kaban_daikin * kaban_kosuu)
    
}