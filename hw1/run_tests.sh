#!/bin/bash

# 軟體測試作業1 - 錯誤觸發測試執行腳本

echo "======================================="
echo "軟體測試作業1 - 錯誤觸發測試"
echo "======================================="

# 測試1: DataProcessor.cpp - 記憶體洩漏
echo ""
echo "1. 測試 DataProcessor.cpp (記憶體洩漏)"
echo "-----------------------------------"
echo "編譯 DataProcessor.cpp..."
if g++ -o DataProcessor DataProcessor.cpp; then
    echo "編譯成功！執行程式..."
    ./DataProcessor
    echo "注意: 這個程式會造成記憶體洩漏。可以使用 Valgrind 檢測："
    echo "valgrind --leak-check=full ./DataProcessor"
else
    echo "編譯失敗！"
fi

# 測試2: MatrixProcessor.cpp - 語法錯誤和const違反
echo ""
echo "2. 測試 MatrixProcessor.cpp (語法錯誤和const違反)"
echo "-----------------------------------------------"
echo "首先嘗試編譯原始的 MatrixProcessor.cpp (應該會失敗):"
if g++ -o MatrixProcessor MatrixProcessor.cpp 2>&1; then
    echo "意外地編譯成功了"
else
    echo "如預期，編譯失敗！"
fi

echo ""
echo "現在編譯修正版本 MatrixProcessor_Fixed.cpp:"
if g++ -o MatrixProcessor_Fixed MatrixProcessor_Fixed.cpp; then
    echo "編譯成功！執行程式..."
    ./MatrixProcessor_Fixed
else
    echo "編譯失敗！"
fi

# 測試3: LoggingSystem.cpp - 競態條件
echo ""
echo "3. 測試 LoggingSystem.cpp (競態條件)"
echo "-----------------------------------"
echo "編譯 LoggingSystem.cpp..."
if g++ -std=c++11 -pthread -o LoggingSystem LoggingSystem.cpp; then
    echo "編譯成功！執行程式多次來觀察競態條件..."
    echo "預期結果應該是 100000，但由於競態條件，實際結果通常會更小："
    echo ""
    for i in {1..3}; do
        echo "執行 $i:"
        ./LoggingSystem | grep "Final count"
    done
else
    echo "編譯失敗！"
fi

# 測試4: ProfileUpdater.cpp - 緩衝區溢位
echo ""
echo "4. 測試 ProfileUpdater.cpp (緩衝區溢位)"
echo "--------------------------------------"
echo "首先嘗試編譯原始的 ProfileUpdater.cpp:"
if g++ -o ProfileUpdater "ProfileUpdater (1).cpp" 2>&1; then
    echo "編譯成功，但可能有警告"
else
    echo "編譯可能有問題"
fi

echo ""
echo "編譯修正版本 ProfileUpdater_Fixed.cpp:"
if g++ -o ProfileUpdater_Fixed ProfileUpdater_Fixed.cpp; then
    echo "編譯成功！執行程式展示緩衝區溢位..."
    ./ProfileUpdater_Fixed
else
    echo "編譯失敗！"
fi

# 測試5: ResourceScheduler.py - 死結
echo ""
echo "5. 測試 ResourceScheduler.py (死結)"
echo "---------------------------------"
echo "首先嘗試執行原始的 ResourceScheduler.py (應該會語法錯誤):"
if python3 ResourceScheduler.py 2>&1; then
    echo "意外地執行成功了"
else
    echo "如預期，執行失敗（語法錯誤）！"
fi

echo ""
echo "執行修正版本 ResourceScheduler_Fixed.py (會產生死結):"
echo "注意：這個程式會進入死結狀態，將在10秒後超時..."
timeout 15 python3 ResourceScheduler_Fixed.py
if [ $? -eq 124 ]; then
    echo "程式因超時而終止 - 這證實了死結的存在！"
else
    echo "程式正常結束"
fi

echo ""
echo "======================================="
echo "所有測試完成！"
echo "======================================="
echo ""
echo "總結發現的錯誤："
echo "1. DataProcessor.cpp: 記憶體洩漏"
echo "2. MatrixProcessor.cpp: 語法錯誤和const correctness違反"
echo "3. LoggingSystem.cpp: 多執行緒競態條件"
echo "4. ProfileUpdater.cpp: 緩衝區溢位漏洞"
echo "5. ResourceScheduler.py: 語法錯誤和死結問題"