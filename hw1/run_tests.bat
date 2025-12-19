@echo off
REM 軟體測試作業1 - 錯誤觸發測試執行腳本 (Windows版本)

echo =======================================
echo 軟體測試作業1 - 錯誤觸發測試
echo =======================================

REM 測試1: DataProcessor.cpp - 記憶體洩漏
echo.
echo 1. 測試 DataProcessor.cpp (記憶體洩漏)
echo -----------------------------------
echo 編譯 DataProcessor.cpp...
g++ -o DataProcessor.exe DataProcessor.cpp
if %errorlevel% equ 0 (
    echo 編譯成功！執行程式...
    DataProcessor.exe
    echo 注意: 這個程式會造成記憶體洩漏。
) else (
    echo 編譯失敗！
)

REM 測試2: MatrixProcessor.cpp - 語法錯誤和const違反
echo.
echo 2. 測試 MatrixProcessor.cpp (語法錯誤和const違反)
echo -----------------------------------------------
echo 首先嘗試編譯原始的 MatrixProcessor.cpp (應該會失敗):
g++ -o MatrixProcessor.exe MatrixProcessor.cpp 2>nul
if %errorlevel% equ 0 (
    echo 意外地編譯成功了
) else (
    echo 如預期，編譯失敗！
)

echo.
echo 現在編譯修正版本 MatrixProcessor_Fixed.cpp:
g++ -o MatrixProcessor_Fixed.exe MatrixProcessor_Fixed.cpp
if %errorlevel% equ 0 (
    echo 編譯成功！執行程式...
    MatrixProcessor_Fixed.exe
) else (
    echo 編譯失敗！
)

REM 測試3: LoggingSystem.cpp - 競態條件
echo.
echo 3. 測試 LoggingSystem.cpp (競態條件)
echo -----------------------------------
echo 編譯 LoggingSystem.cpp...
g++ -std=c++11 -pthread -o LoggingSystem.exe LoggingSystem.cpp
if %errorlevel% equ 0 (
    echo 編譯成功！執行程式多次來觀察競態條件...
    echo 預期結果應該是 100000，但由於競態條件，實際結果通常會更小：
    echo.
    echo 執行 1:
    LoggingSystem.exe | findstr "Final count"
    echo 執行 2:
    LoggingSystem.exe | findstr "Final count"
    echo 執行 3:
    LoggingSystem.exe | findstr "Final count"
) else (
    echo 編譯失敗！
)

REM 測試4: ProfileUpdater.cpp - 緩衝區溢位
echo.
echo 4. 測試 ProfileUpdater.cpp (緩衝區溢位)
echo --------------------------------------
echo 編譯修正版本 ProfileUpdater_Fixed.cpp:
g++ -o ProfileUpdater_Fixed.exe ProfileUpdater_Fixed.cpp
if %errorlevel% equ 0 (
    echo 編譯成功！執行程式展示緩衝區溢位...
    ProfileUpdater_Fixed.exe
) else (
    echo 編譯失敗！
)

REM 測試5: ResourceScheduler.py - 死結
echo.
echo 5. 測試 ResourceScheduler.py (死結)
echo ---------------------------------
echo 執行修正版本 ResourceScheduler_Fixed.py (會產生死結):
echo 注意：這個程式會進入死結狀態...
echo 請手動按 Ctrl+C 來終止程式如果它卡住了
python ResourceScheduler_Fixed.py

echo.
echo =======================================
echo 所有測試完成！
echo =======================================
echo.
echo 總結發現的錯誤：
echo 1. DataProcessor.cpp: 記憶體洩漏
echo 2. MatrixProcessor.cpp: 語法錯誤和const correctness違反
echo 3. LoggingSystem.cpp: 多執行緒競態條件
echo 4. ProfileUpdater.cpp: 緩衝區溢位漏洞
echo 5. ResourceScheduler.py: 語法錯誤和死結問題

pause