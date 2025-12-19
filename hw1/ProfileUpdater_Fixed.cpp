#include <iostream>
#include <string>
#include <cstring>
#include <vector>

// This program simulates a user profile management system
// with a buffer overflow vulnerability.

// Define a simple structure for a user profile.
struct UserProfile {
    char username[1]; // Buffer of only 1 character - THIS IS THE VULNERABILITY
    int user_id;
    char profile_status;
    bool is_active;
    int last_login_year;
    
    // Default constructor for a new profile.
    UserProfile() : user_id(0), profile_status('A'), is_active(true), last_login_year(2025) {
        memset(username, 0, sizeof(username));
        // FIXED: profile_status is a char, not an array
    }
};

// A helper function to print the user profile details for debugging.
void printProfile(const UserProfile& profile) {
    std::cout << "--- User Profile Details ---" << std::endl;
    std::cout << "Username: " << profile.username << std::endl;
    std::cout << "User ID: " << profile.user_id << std::endl;
    std::cout << "Status: " << profile.profile_status << std::endl;
    std::cout << "Is Active: " << (profile.is_active? "Yes" : "No") << std::endl;
    std::cout << "Last Login: " << profile.last_login_year << std::endl;
    std::cout << "----------------------------" << std::endl;
}

void updateUserProfile(UserProfile& profile, const std::string& newUsername) {
    // A placeholder for authentication and validation logic.
    std::cout << "Authenticating user..." << std::endl;
    //...
    std::cout << "Updating user profile with new username: " << newUsername << std::endl;
    
    // VULNERABILITY: strcpy doesn't check buffer bounds
    // username buffer is only 1 character but we're copying a potentially long string
    strcpy(profile.username, newUsername.c_str());
    
    std::cout << "Profile update attempt complete." << std::endl;
}

// The main function demonstrating the vulnerability.
int main() {
    std::cout << "=== Testing Buffer Overflow Vulnerability ===" << std::endl;
    
    UserProfile profile;
    std::cout << "\nInitial profile:" << std::endl;
    printProfile(profile);
    
    // Test case 1: Normal case (still overflows due to null terminator)
    std::cout << "\n--- Test Case 1: Single character username ---" << std::endl;
    updateUserProfile(profile, "A");
    printProfile(profile);
    
    // Test case 2: Buffer overflow with longer username
    std::cout << "\n--- Test Case 2: Long username (Buffer Overflow) ---" << std::endl;
    std::string longUsername = "ThisUsernameIsWayTooLongForTheBuffer";
    std::cout << "Attempting to set username to: " << longUsername << std::endl;
    std::cout << "Username length: " << longUsername.length() << " characters" << std::endl;
    std::cout << "Buffer size: 1 character" << std::endl;
    
    updateUserProfile(profile, longUsername);
    
    std::cout << "\nProfile after buffer overflow:" << std::endl;
    printProfile(profile);
    
    std::cout << "\n=== Buffer overflow may have corrupted adjacent memory! ===" << std::endl;
    
    return 0;
}