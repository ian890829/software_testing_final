# 軟體測試作業1 - 錯誤觸發測試案例

## 1. DataProcessor.cpp - 記憶體洩漏測試案例

**錯誤描述：** 在 `processLargeFile` 函數中，每次迴圈都會使用 `new` 建立 `DataRecord` 物件，但從未使用 `delete` 釋放記憶體，造成記憶體洩漏。

**測試案例：**
```cpp
// 編譯並執行 DataProcessor.cpp
// 預期結果：處理10000筆記錄後造成記憶體洩漏
// 可使用記憶體分析工具（如 Valgrind）檢測記憶體洩漏
```

**觸發方法：**
1. 編譯程式：`g++ -o DataProcessor DataProcessor.cpp`
2. 執行程式：`./DataProcessor`
3. 程式會建立包含10000行的檔案並處理，每行都會造成記憶體洩漏

---

## 2. MatrixProcessor.cpp - 編譯錯誤和語法錯誤測試案例

**錯誤描述：** 
- 第27行：`non_const_matrix = 999;` 試圖將整數賦值給指標變數（語法錯誤）
- main 函數為空，無法觸發 `process_matrix` 函數

**測試案例：**
```cpp
// 直接編譯會產生編譯錯誤
// 錯誤：cannot convert 'int' to 'int**' in assignment
```

**觸發方法：**
1. 嘗試編譯：`g++ -o MatrixProcessor MatrixProcessor.cpp`
2. 編譯器會顯示語法錯誤

**修正後的測試案例（觸發邏輯錯誤）：**
將第27行改為 `non_const_matrix[0][0] = 999;` 並添加main函數測試代碼

---

## 3. ResourceScheduler.py - 死結測試案例

**錯誤描述：** 
- 第16行：`task_queue =` 語法錯誤（不完整的賦值）
- 兩個執行緒函數以相反順序取得鎖，會造成死結

**測試案例：**
```python
# 修正語法錯誤後，執行會造成死結
# worker_thread_a: 先鎖A再鎖B
# worker_thread_b: 先鎖B再鎖A
```

**觸發方法：**
1. 修正第16行為 `task_queue = []`
2. 添加主程式代碼啟動兩個執行緒
3. 執行程式會進入死結狀態

---

## 4. LoggingSystem.cpp - 競態條件測試案例

**錯誤描述：** 全域變數 `total_logs_processed` 在多執行緒環境下沒有適當的同步保護，造成競態條件。

**測試案例：**
```cpp
// 執行程式多次，會發現最終計數值不一致
// 預期值：10 threads × 10000 logs = 100000
// 實際值：由於競態條件，通常小於100000
```

**觸發方法：**
1. 編譯：`g++ -std=c++11 -pthread -o LoggingSystem LoggingSystem.cpp`
2. 多次執行：`./LoggingSystem`
3. 觀察 "Final count of logs processed" 的值會小於期望的100000

---

## 5. ProfileUpdater.cpp - 緩衝區溢位測試案例

**錯誤描述：** 
- `username` 陣列大小只有1個字元，但使用 `strcpy` 複製可能很長的字串
- 第20行：`memset(profile_status, 0, sizeof(profile_status));` 錯誤，profile_status是char不是陣列

**測試案例：**
```cpp
// 傳入超過1個字元的用戶名會造成緩衝區溢位
// main函數為空，需要添加測試代碼
```

**觸發方法：**
需要先修正編譯錯誤，然後：
1. 在main函數中建立UserProfile物件
2. 呼叫updateUserProfile並傳入長字串（如"LongUsername"）
3. 會造成緩衝區溢位，可能覆寫相鄰的記憶體區域

---

## 建議的完整測試案例代碼

### 修正並測試 MatrixProcessor.cpp
```cpp
// 在 main 函數中添加：
int main() {
    const int rows = 2, cols = 2;
    int matrix_data[2][2] = {{1, 2}, {3, 4}};
    int* matrix_ptrs[2] = {matrix_data[0], matrix_data[1]};
    const int* const* matrix = const_cast<const int* const*>(matrix_ptrs);
    
    process_matrix(matrix, rows, cols);
    return 0;
}
```

### 修正並測試 ResourceScheduler.py
```python
# 在文件末尾添加：
if __name__ == "__main__":
    task_queue = []  # 修正語法錯誤
    
    logging.info("Creating threads that will deadlock...")
    
    # 建立會造成死結的執行緒
    thread_a = threading.Thread(target=worker_thread_a, args=("ThreadA",))
    thread_b = threading.Thread(target=worker_thread_b, args=("ThreadB",))
    
    thread_a.start()
    thread_b.start()
    
    thread_a.join()
    thread_b.join()
    
    logging.info("Program completed.")
```

### 修正並測試 ProfileUpdater.cpp
```cpp
// 在 main 函數中添加：
int main() {
    UserProfile profile;
    std::cout << "Testing buffer overflow vulnerability..." << std::endl;
    
    printProfile(profile);
    
    // 這個長字串會造成緩衝區溢位
    std::string longUsername = "ThisUsernameIsWayTooLongForTheBuffer";
    updateUserProfile(profile, longUsername);
    
    printProfile(profile);
    return 0;
}
```

這些測試案例能夠有效觸發每個程式中的錯誤，展示不同類型的軟體缺陷。