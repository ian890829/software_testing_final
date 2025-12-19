#include <iostream>
#include <vector>
#include <string>

// This program demonstrates a subtle logic error involving complex pointer
// declarations and a violation of const correctness.

void process_matrix(const int* const* matrix, int rows, int cols) {
    std::cout << "Processing a matrix with a complex pointer declaration." << std::endl;
    
    // The function signature indicates that the matrix and its contents are const.
    // This is a contract that should not be broken.
    
    for (int i = 0; i < rows; ++i) {
        for (int j = 0; j < cols; ++j) {
            // A placeholder for complex calculations.
            int value = matrix[i][j];
            std::cout << "Reading value at [" << i << "][" << j << "]: " << value << std::endl;
        }
    }
    
    // FAULT: Cast away const and modify the matrix
    int** non_const_matrix = const_cast<int**>(matrix);
    
    // Attempt to modify a value. This is the point of the error state.
    std::cout << "Attempting to modify value at [0][0] from " << matrix[0][0] << " to 999..." << std::endl;
    non_const_matrix[0][0] = 999;  // FIXED: Actually modify the matrix element
    
    std::cout << "Modification attempt complete." << std::endl;
    std::cout << "New value at [0][0]: " << matrix[0][0] << std::endl;
}

// The main function to set up and demonstrate the fault.
int main() {
    // Create a test matrix
    const int rows = 2, cols = 2;
    int matrix_data[2][2] = {{10, 20}, {30, 40}};
    int* matrix_ptrs[2] = {matrix_data[0], matrix_data[1]};
    const int* const* matrix = const_cast<const int* const*>(matrix_ptrs);
    
    std::cout << "=== Testing const correctness violation ===" << std::endl;
    process_matrix(matrix, rows, cols);
    
    return 0;
}