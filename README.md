# MD5 Hash Tool

**Version:** 1.0  
**Author:** Pawel Regula  
**Created:** 16.05.2024  
**Last Modified:** 16.05.2024

---

## Overview

**MD5 Hash Tool** is a robust Bash-based utility featuring a graphical user interface (GUI) powered by **Zenity**. It simplifies file integrity verification and comparison tasks, making it easy to check files and directories without command-line arguments.

This tool is designed to help users quickly verify data integrity, detect duplicates, and compare directory structures based on content hash rather than just filenames.

## Features

* **Compare Two Files:** Verify if two files are identical based on their MD5 checksums.
* **Compare Two Folders:**
    * Recursively scans all files in selected directories.
    * Determines if folders are identical content-wise.
    * Reports the exact number of differences found.
* **Search File in Folder:** Checks if a specific file (based on its hash) exists anywhere within a target directory structure.
* **Single File Hash:** Calculates and displays the MD5 value of a selected file.
* **Batch Hash Generation:** Recursively calculates and lists MD5 hashes for every file within a selected folder.
* **User-Friendly GUI:** Features intuitive file/folder pickers and result dialogs using Zenity.

## Prerequisites

To run this tool, ensure you are running a Linux environment with **Bash**.

**Required Packages:**
* `bash`
* `zenity` (Core GUI component)
* `coreutils` (Provides `md5sum`)
* `awk`

## Limitations
Performance: Processing very large directories with thousands of files may take time.

## License
Project available under the MIT license.