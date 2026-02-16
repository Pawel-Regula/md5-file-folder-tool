#!/bin/bash
#
# Author           : Pawel Regula
# Created On       : 16.05.2024
# Last Modified On : 16.05.2024
# Version          : 1.0
#
# Description      :
# MD5 Hash Tool
#
# 1. Compare two files by MD5 hash.
# 2. Compare two folders by MD5 hash:
#    a) Determine if folders are different or identical.
#    b) Display the number of differences.
# 3. Compare a file with a folder (check if a file with a specific MD5 exists in the folder).
# 4. Display the MD5 value of a specific file.
# 5. Display MD5 hashes for all files in a folder.

# Function to calculate MD5 for a single file
calculateMD5() {
    local file="$1"
   
    md5sum "$file" | awk '{ print $1 }'
}

# Function to recursively search folders and calculate md5sum for files
calculateMD5ForFolder() {
    local folder="$1"
    local file_list=()
    
    # Recursive function to add files to the array or dive into subdirectories
    createRecursiveFileList() {
        local current_folder="$1"
        for entry in "$current_folder"/*; do
            if [ -f "$entry" ]; then
                file_list+=("$entry")
            elif [ -d "$entry" ]; then
                createRecursiveFileList "$entry"
            fi
        done
    }

    createRecursiveFileList "$folder"
    
    for file in "${file_list[@]}"; do
        md5sum "$file"
    done | awk '{ print $1, $2 }'
}

selectFile() {
   local file=$(zenity --file-selection --title="Select File")
   
   if [ $? -eq 1 ]; then
        echo ""
    else
        echo "$file"
    fi
}

# Function to select a folder
selectFolder() {
    local folder=$(zenity --file-selection --directory --title="Select Folder")

    if [ $? -eq 1 ]; then
        echo ""
    else
        echo "$folder"
    fi
}

# 1. Compare two files by MD5 hash
compareFiles() {
    local file1="$1"
    local file2="$2"
    
    local md5_file1=$(calculateMD5 "$file1")
    local md5_file2=$(calculateMD5 "$file2")

    if [ "$md5_file1" == "$md5_file2" ]; then
        zenity --info --text="Files are identical."
    else
        zenity --info --text="Files are different."
    fi
}

# 2. Compare two folders by MD5 hash
compareFolders() {
    local folder1="$1"
    local folder2="$2"
    local differences=0

    if [ -z "$folder1" ] || [ -z "$folder2" ]; then
        return
    fi

    for file1 in "$folder1"/*; do
        local md5_file1=$(calculateMD5 "$file1")
        local file2_in_folder2=false

        for file2 in "$folder2"/*; do
            local md5_file2=$(calculateMD5 "$file2")

            if [ "$md5_file1" == "$md5_file2" ]; then
                file2_in_folder2=true
                break
            fi
        done

        if [ "$file2_in_folder2" == false ]; then
            differences=$((differences + 1))
        fi
    done

    # Loop through folder2 to find files that don't exist in folder1
    for file2 in "$folder2"/*; do
        local md5_file2=$(calculateMD5 "$file2")
        local file2_in_folder1=false

        for file1 in "$folder1"/*; do
            local md5_file1=$(calculateMD5 "$file1")

            if [ "$md5_file1" == "$md5_file2" ]; then
                file2_in_folder1=true
                break
            fi
        done

        if [ "$file2_in_folder1" == false ]; then
            differences=$((differences + 1))
        fi
    done

    if [ "$differences" -eq 0 ]; then
        zenity --info --text="Folders are identical."
    else
        zenity --info --text="Folders differ. Number of differences: $differences"
    fi
}

# 3. Compare file and folder
compareFileWithFolder() {
    local file="$1"
    local folder="$2"
    
    local md5_file=$(calculateMD5 "$file")
    
    local found=0
    for md5 in $(calculateMD5ForFolder "$folder" | awk '{ print $1 }'); do
        if [ "$md5" == "$md5_file" ]; then
            found=1
            break
        fi
    done

    if [ $found -eq 1 ]; then
        zenity --info --text="File with the given MD5 hash exists in the folder."
    else
        zenity --info --text="File with the given MD5 hash does not exist in the folder."
    fi
}

# 4. Display MD5 value for a specific file
showMD5ForFile() {
    local file="$1"
    local md5=$(calculateMD5 "$file")
    zenity --info --text="MD5 for $file:\n$md5"
}

# 5. Display all MD5 hashes for files in a folder
showMD5ForFolder() {
    local folder="$1"
    local md5s=$(calculateMD5ForFolder "$folder")
    zenity --info --text="MD5 hashes for files in $folder:\n$md5s"
}

# 6. Display help panel
showHelpPanel() {
    zenity --info --text="MD5 Hash Tool:
    
    1. Compare two files -> Compares two files based on their MD5 hashes.
    2. Compare two folders -> Compares all files in two selected folders based on MD5 hashes.
    3. Compare file with folder -> Checks if a file with the specific MD5 hash exists in the selected folder.
    4. Show MD5 for file -> Displays the MD5 hash for the selected file.
    5. Show all MD5s in folder -> Displays MD5 hashes for all files in the selected folder."
}

showAuthorInfo() {
    zenity --info --text="MD5 Hash Tool\nCurrent Version: 1.0\nAuthor: Pawel Regula"
}

menuPanel() {
    while true; do
        local choice=$(zenity --list --title="MD5 Tool" --column="Option" \
            "Compare two files" \
            "Compare two folders" \
            "Compare file with folder" \
            "Show MD5 for file" \
            "Show all MD5s in folder" \
            "Help" \
            "Version and Author Info")
        
        if [ $? -eq 1 ]; then
            exit 0
        fi

        # Execute appropriate function based on choice
        case "$choice" in
            "Compare two files")
                local file1=$(selectFile)
                if [ -z "$file1" ]; then continue; fi
                local file2=$(selectFile)
                if [ -z "$file2" ]; then continue; fi
                compareFiles "$file1" "$file2"
                ;;
            "Compare two folders")
                local folder1=$(selectFolder)
                if [ -z "$folder1" ]; then continue; fi
                local folder2=$(selectFolder)
                if [ -z "$folder2" ]; then continue; fi
                compareFolders "$folder1" "$folder2"
                ;;
            "Compare file with folder")
                local file=$(selectFile)
                if [ -z "$file" ]; then continue; fi
                local folder=$(selectFolder)
                if [ -z "$folder" ]; then continue; fi
                compareFileWithFolder "$file" "$folder"
                ;;
            "Show MD5 for file")
                local file=$(selectFile)
                if [ -z "$file" ]; then continue; fi
                showMD5ForFile "$file"
                ;;
            "Show all MD5s in folder")
                local folder=$(selectFolder)
                if [ -z "$folder" ]; then continue; fi
                showMD5ForFolder "$folder"
                ;;
            "Help")
                showHelpPanel
                ;;
            "Version and Author Info")
                showAuthorInfo
                ;;
            *)
                exit 0
                ;;
        esac
    done
}

menuPanel