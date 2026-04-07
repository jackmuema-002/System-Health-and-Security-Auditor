#!/bin/bash

# ============================================================
# SYSTEM HEALTH AND SECURITY AUDITOR (SHSA)
# ============================================================
# Author      : Group Six Project
# Description : A menu-driven Bash script that audits system
#               health, file permissions, processes, network,
#               and log files.
# Usage       : bash shsa.sh
# ============================================================

# ========== GLOBAL VARIABLES ==========
TOOL_NAME="System Health and Security Auditor (SHSA)"
LOG_FILE="error.log"
REPORT_FILE="audit_report.txt"
REPORTS_DIR="reports"
CPU_THRESHOLD=80
DISK_THRESHOLD=80

# ========== LOGGING ==========
log_error() {
    echo "$(date) - ERROR - $1" >> "$LOG_FILE"
}

log_action() {
    echo "$(date) - $1" >> "$REPORTS_DIR/shsa_access.log"
}

# ========== HEADER ==========
show_header() {
    clear
    echo "============================================================"
    echo "   $TOOL_NAME"
    echo "============================================================"
    echo "User      : $(whoami)"
    echo "Directory : $(pwd)"
    echo "Date/Time : $(date)"
    echo "------------------------------------------------------------"
}

# ========== HELP MENU ==========
show_help() {
    show_header
    echo "HELP - Available Menu Options"
    echo "------------------------------------------------------------"
    echo "  1.  System Environment and Information"
    echo "  2.  File System and Permissions Audit"
    echo "  3.  Process Management"
    echo "  4.  Network and Connectivity"
    echo "  5.  Log File Analysis"
    echo "  6.  Disk Usage Check"
    echo "  7.  Pipes and Filters Demo"
    echo "  8.  Email Audit Report"
    echo "  9.  Open Report in vi"
    echo "  10. Full System Summary"
    echo "  11. Help"
    echo "  0.  Exit"
    echo "------------------------------------------------------------"
    echo "Reports are saved in : $REPORTS_DIR/"
    echo "Errors are logged to : $LOG_FILE"
    echo "------------------------------------------------------------"
    read -p "Press Enter to return to menu..."
}

# ========== INIT REPORTS DIRECTORY ==========
init_reports_dir() {
    if [ ! -d "$REPORTS_DIR" ]; then
        mkdir "$REPORTS_DIR"
        echo "Created reports directory: $REPORTS_DIR"
    fi
}

# ============================================================
# MODULE 1 - SYSTEM ENVIRONMENT AND INFORMATION
# ============================================================
system_info() {
    show_header
    echo "--- System Environment and Information ---"
    echo ""

    echo "Current User  : $(whoami)"
    echo "HOME Variable : $HOME"
    echo "USER Variable : $USER"
    echo "Shell         : $SHELL"
    echo ""

    echo "Working Directory:"
    pwd
    echo ""

    echo "System Uptime:"
    uptime
    echo ""

    echo "Hostname      : $(hostname)"
    echo "Kernel Version: $(uname -r)"
    echo "OS Type       : $(uname -o)"
    echo ""

    echo "PATH Variable (one entry per line):"
    echo $PATH | tr ':' '\n'
    echo ""

    echo "CPU Threshold set to  : $CPU_THRESHOLD%"
    echo "Disk Threshold set to : $DISK_THRESHOLD%"
    echo ""

    echo "Memory Usage:"
    free -h
    echo ""

    log_action "Checked system environment info"
    read -p "Press Enter to return to menu..."
}

# ============================================================
# MODULE 2 - FILE SYSTEM AND PERMISSIONS AUDIT
# ============================================================
filesystem_audit() {
    show_header
    echo "--- File System and Permissions Audit ---"
    echo ""

    read -p "Enter directory to audit (default: /tmp): " TARGET_DIR

    if [ -z "$TARGET_DIR" ]; then
        TARGET_DIR="/tmp"
    fi

    if [ ! -d "$TARGET_DIR" ]; then
        echo "Error: Directory '$TARGET_DIR' does not exist."
        log_error "Directory not found: $TARGET_DIR"
        read -p "Press Enter to return to menu..."
        return
    fi

    echo "Auditing: $TARGET_DIR"
    echo ""

    # Create reports directory if it does not exist
    init_reports_dir

    # Write report header using output redirection (>>)
    echo "======================================" >> "$REPORTS_DIR/$REPORT_FILE"
    echo "SHSA Audit Report" >> "$REPORTS_DIR/$REPORT_FILE"
    echo "Generated : $(date)" >> "$REPORTS_DIR/$REPORT_FILE"
    echo "Directory : $TARGET_DIR" >> "$REPORTS_DIR/$REPORT_FILE"
    echo "======================================" >> "$REPORTS_DIR/$REPORT_FILE"

    # ---- Find files with 777 permissions using find ----
    echo "Files with 777 permissions:"
    echo "--- Files with 777 permissions ---" >> "$REPORTS_DIR/$REPORT_FILE"

    found=0
    for f in $(find "$TARGET_DIR" -maxdepth 4 -perm 0777 -type f 2>> "$LOG_FILE"); do
        echo "  INSECURE: $f"
        echo "  INSECURE: $f" >> "$REPORTS_DIR/$REPORT_FILE"
        found=1
    done

    if [ $found -eq 0 ]; then
        echo "  No 777-permission files found."
        echo "  No 777-permission files found." >> "$REPORTS_DIR/$REPORT_FILE"
    fi
    echo ""

    # ---- Pattern-based search: *.log files ----
    echo "Pattern search - *.log files:"
    echo "--- Pattern: *.log files ---" >> "$REPORTS_DIR/$REPORT_FILE"

    count=0
    for f in $(find "$TARGET_DIR" -maxdepth 4 -name "*.log" -type f 2>> "$LOG_FILE"); do
        echo "  Found: $f"
        echo "  $f" >> "$REPORTS_DIR/$REPORT_FILE"
        count=$((count + 1))
    done
    echo "  Total *.log files found: $count"
    echo "  Total *.log files: $count" >> "$REPORTS_DIR/$REPORT_FILE"
    echo ""

    # ---- Pattern-based search: temp_? files ----
    echo "Pattern search - temp_? files:"
    echo "--- Pattern: temp_? files ---" >> "$REPORTS_DIR/$REPORT_FILE"

    count2=0
    for f in $(find "$TARGET_DIR" -maxdepth 4 -name "temp_?" -type f 2>> "$LOG_FILE"); do
        echo "  Found: $f"
        echo "  $f" >> "$REPORTS_DIR/$REPORT_FILE"
        count2=$((count2 + 1))
    done
    echo "  Total temp_? files found: $count2"
    echo "  Total temp_? files: $count2" >> "$REPORTS_DIR/$REPORT_FILE"
    echo ""

    # ---- World-writable directories ----
    echo "World-writable directories:"
    echo "--- World-writable directories ---" >> "$REPORTS_DIR/$REPORT_FILE"

    ww=0
    for d in $(find "$TARGET_DIR" -maxdepth 4 -type d -perm -o+w 2>> "$LOG_FILE"); do
        echo "  WARNING: $d"
        echo "  WARNING: $d" >> "$REPORTS_DIR/$REPORT_FILE"
        ww=$((ww + 1))
    done

    if [ $ww -eq 0 ]; then
        echo "  No world-writable directories found."
        echo "  None found." >> "$REPORTS_DIR/$REPORT_FILE"
    fi
    echo ""

    echo "======================================" >> "$REPORTS_DIR/$REPORT_FILE"
    echo "End of Audit Report" >> "$REPORTS_DIR/$REPORT_FILE"
    echo "======================================" >> "$REPORTS_DIR/$REPORT_FILE"
    echo "" >> "$REPORTS_DIR/$REPORT_FILE"

    echo "Audit complete. Report saved to: $REPORTS_DIR/$REPORT_FILE"
    log_action "File system audit completed for $TARGET_DIR"
    read -p "Press Enter to return to menu..."
}

# ============================================================
# MODULE 3 - PROCESS MANAGEMENT
# ============================================================

# Show top 5 CPU-consuming processes using ps, sort, head
show_top_processes() {
    echo "Top 5 CPU-Consuming Processes:"
    echo "------------------------------------------------------------"
    ps aux --no-headers | sort -rn -k3 | head -5 | awk '{printf "PID: %-8s USER: %-10s CPU: %-6s CMD: %s\n", $2, $1, $3, $11}'
    echo ""
}

# Start a background process and capture its PID
start_bg_process() {
    sleep 300 &
    BG_PID=$!
    echo "$BG_PID" > /tmp/shsa_bg.pid
    echo "Background process started: sleep 300"
    echo "PID: $BG_PID"
    log_action "Background process started with PID $BG_PID"
    echo ""
}

# Check if a process exists by name; return exit status 0 or 1
check_process() {
    read -p "Enter process name to search: " PROC_NAME

    if [ -z "$PROC_NAME" ]; then
        echo "No process name entered."
        return
    fi

    if pgrep -x "$PROC_NAME" > /dev/null 2>&1; then
        echo "Process '$PROC_NAME' is RUNNING. (exit status: 0)"
        pgrep -a "$PROC_NAME" | head -5
    else
        echo "Process '$PROC_NAME' NOT found. (exit status: 1)"
    fi
    echo ""
}

# Kill a process by PID with confirmation prompt
kill_process() {
    read -p "Enter PID to kill: " KILL_PID

    if [ -z "$KILL_PID" ]; then
        echo "No PID entered."
        return
    fi

    read -p "Are you sure you want to kill PID $KILL_PID? [y/N]: " CONFIRM

    if [ "$CONFIRM" = "y" ] || [ "$CONFIRM" = "Y" ]; then
        if kill -15 "$KILL_PID" 2>> "$LOG_FILE"; then
            echo "Process $KILL_PID terminated."
            log_action "Killed PID $KILL_PID"
        else
            echo "Failed to kill PID $KILL_PID. Check $LOG_FILE"
            log_error "Failed to kill PID $KILL_PID"
        fi
    else
        echo "Kill operation cancelled."
    fi
    echo ""
}

# Show status of the SHSA background process
list_bg_process() {
    if [ -f /tmp/shsa_bg.pid ]; then
        SAVED_PID=$(cat /tmp/shsa_bg.pid)
        if kill -0 "$SAVED_PID" 2>/dev/null; then
            echo "SHSA background process is RUNNING."
            echo "PID: $SAVED_PID"
        else
            echo "Saved PID $SAVED_PID is no longer running."
        fi
    else
        echo "No SHSA background process on record."
    fi
    echo ""
}

# Process management sub-menu
process_management() {
    while true; do
        show_header
        echo "--- Process Management ---"
        echo ""
        echo "1. Show top 5 CPU processes"
        echo "2. Start a background process"
        echo "3. Check if a process exists"
        echo "4. Kill a process by PID"
        echo "5. Show SHSA background process"
        echo "0. Back to main menu"
        echo "------------------------------------------------------------"
        read -p "Choose option: " proc_choice

        case $proc_choice in
            1) show_top_processes ;;
            2) start_bg_process ;;
            3) check_process ;;
            4) kill_process ;;
            5) list_bg_process ;;
            0) return ;;
            *) echo "Invalid option." ;;
        esac

        read -p "Press Enter to continue..."
    done
}

# ============================================================
# MODULE 4 - NETWORKING AND CONNECTIVITY
# ============================================================
network_check() {
    show_header
    echo "--- Network and Connectivity ---"
    echo ""

    # Ping 8.8.8.8
    echo "Pinging 8.8.8.8 (Google DNS)..."
    if ping -c 4 8.8.8.8 > /dev/null 2>&1; then
        echo "Result: Internet is REACHABLE. (8.8.8.8 responded)"
    else
        echo "Result: Internet UNREACHABLE. (8.8.8.8 did not respond)"
    fi
    echo ""

    # Extract local IP address using ip addr and awk
    echo "Local IP Address:"
    if command -v ip > /dev/null 2>&1; then
        ip addr show | grep 'inet ' | grep -v '127.0.0.1' | awk '{print "  IP: " $2}' | head -3
    elif command -v ifconfig > /dev/null 2>&1; then
        ifconfig | grep 'inet ' | grep -v '127.0.0.1' | awk '{print "  IP: " $2}' | head -3
    else
        echo "  Could not detect IP. No ip/ifconfig found."
    fi
    echo ""

    # Show network interfaces
    echo "Network Interfaces:"
    if command -v ip > /dev/null 2>&1; then
        ip addr show | grep -E '^\w|inet ' | sed 's/^/  /'
    fi
    echo ""

    # TCP port check using /dev/tcp (telnet-like check)
    read -p "Enter hostname to test (default: google.com): " CHECK_HOST
    if [ -z "$CHECK_HOST" ]; then
        CHECK_HOST="google.com"
    fi

    read -p "Enter port to test (default: 80): " CHECK_PORT
    if [ -z "$CHECK_PORT" ]; then
        CHECK_PORT=80
    fi

    echo "Testing $CHECK_HOST on port $CHECK_PORT..."
    if timeout 5 bash -c "echo > /dev/tcp/$CHECK_HOST/$CHECK_PORT" 2>/dev/null; then
        echo "Result: Port $CHECK_PORT on $CHECK_HOST is OPEN."
    else
        echo "Result: Port $CHECK_PORT on $CHECK_HOST is CLOSED or unreachable."
    fi
    echo ""

    # DNS lookup
    echo "DNS Lookup for google.com:"
    if command -v host > /dev/null 2>&1; then
        host google.com | head -3
    elif command -v nslookup > /dev/null 2>&1; then
        nslookup google.com | head -5
    else
        echo "  No DNS tool found (host/nslookup)."
    fi
    echo ""

    log_action "Network check completed"
    read -p "Press Enter to return to menu..."
}

# ============================================================
# MODULE 5 - LOG FILE ANALYSIS
# ============================================================
log_analysis() {
    show_header
    echo "--- Log File Analysis ---"
    echo ""

    init_reports_dir

    # Define an array of log files to analyse
    log_files[0]="/var/log/syslog"
    log_files[1]="/var/log/auth.log"
    log_files[2]="/var/log/kern.log"
    log_files[3]="/var/log/messages"

    LOG_REPORT="$REPORTS_DIR/log_analysis_$(date '+%Y%m%d_%H%M%S').txt"

    # Create report using > (overwrite/create new file)
    echo "======================================" > "$LOG_REPORT"
    echo "SHSA Log Analysis Report" >> "$LOG_REPORT"
    echo "Generated: $(date)" >> "$LOG_REPORT"
    echo "======================================" >> "$LOG_REPORT"
    echo "" >> "$LOG_REPORT"

    total_errors=0

    # for loop: iterate through each log file in the array
    for logfile in "${log_files[@]}"; do
        echo "Log File: $logfile"

        # Check if file exists
        if [ ! -f "$logfile" ]; then
            echo "  File not found. Skipping."
            echo "[SKIP] $logfile - not found" >> "$LOG_REPORT"
            echo "" >> "$LOG_REPORT"
            echo ""
            continue
        fi

        # Check if file is readable
        if [ ! -r "$logfile" ]; then
            echo "  Permission denied. Cannot read file."
            echo "[DENIED] $logfile" >> "$LOG_REPORT"
            echo ""
            continue
        fi

        # Count error occurrences using grep
        error_count=$(grep -ic "error" "$logfile" 2>/dev/null)
        if [ $? -ne 0 ]; then
            error_count=0
        fi

        # Count warning occurrences
        warn_count=$(grep -ic "warn" "$logfile" 2>/dev/null)
        if [ $? -ne 0 ]; then
            warn_count=0
        fi

        # Count total lines using wc
        total_lines=$(wc -l < "$logfile")

        echo "  Total lines : $total_lines"
        echo "  Errors      : $error_count"
        echo "  Warnings    : $warn_count"

        # Show last 3 error lines for context
        echo "  Recent error entries:"
        grep -im 3 "error" "$logfile" 2>/dev/null | head -3 | sed 's/^/    /'

        echo ""

        # Write to report file using >>
        echo "File: $logfile" >> "$LOG_REPORT"
        echo "Lines: $total_lines   Errors: $error_count   Warnings: $warn_count" >> "$LOG_REPORT"
        echo "" >> "$LOG_REPORT"

        total_errors=$((total_errors + error_count))
    done

    echo "------------------------------------------------------------"
    echo "Total ERROR entries found across all logs: $total_errors"
    echo "" >> "$LOG_REPORT"
    echo "Total errors across all logs: $total_errors" >> "$LOG_REPORT"
    echo ""

    echo "Log analysis saved to: $LOG_REPORT"
    log_action "Log analysis completed"
    read -p "Press Enter to return to menu..."
}

# ============================================================
# MODULE 6 - DISK USAGE CHECK
# ============================================================
disk_usage_check() {
    show_header
    echo "--- Disk Usage Check ---"
    echo ""
    echo "Disk Threshold: $DISK_THRESHOLD%"
    echo ""

    echo "All Mounted Filesystems:"
    df -h
    echo ""

    echo "Threshold Analysis:"
    echo "------------------------------------------------------------"

    # while loop: read each line from df output
    df -h | while read line; do
        usage=$(echo $line | awk '{print $5}' | tr -d '%')

        # if-else: compare usage against threshold
        if echo "$usage" | grep -qE '^[0-9]+$'; then
            mount=$(echo $line | awk '{print $6}')

            if [ "$usage" -ge "$DISK_THRESHOLD" ]; then
                echo "  WARNING : $mount is at $usage% (threshold: $DISK_THRESHOLD%)"
            else
                echo "  OK      : $mount is at $usage% - System Healthy"
            fi
        fi
    done

    echo ""
    log_action "Disk usage check completed"
    read -p "Press Enter to return to menu..."
}

# ============================================================
# MODULE 7 - PIPES AND FILTERS DEMO
# ============================================================
pipes_and_filters() {
    show_header
    echo "--- Pipes and Filters Demonstration ---"
    echo "Commands: grep | awk | sed | wc | sort | uniq"
    echo ""

    # 1. grep: count lines with a colon in /etc/passwd
    echo "1. grep - Count lines containing ':' in /etc/passwd:"
    count=$(grep -c ":" /etc/passwd 2>/dev/null)
    echo "   Lines found: $count"
    echo ""

    # 2. awk: extract username and shell
    echo "2. awk - Extract username and shell from /etc/passwd:"
    awk -F: '$7 !~ /nologin|false/ {print "   User: " $1 "  Shell: " $7}' /etc/passwd 2>/dev/null | head -8
    echo ""

    # 3. sed: replace 'root' with '[ADMIN]'
    echo "3. sed - Replace 'root' with '[ADMIN]' in /etc/passwd (first 3 lines):"
    head -3 /etc/passwd | sed 's/root/[ADMIN]/g' | sed 's/^/   /'
    echo ""

    # 4. wc: count lines, words, characters
    echo "4. wc - Line, word, and character count of /etc/passwd:"
    wc -lwc /etc/passwd | awk '{print "   Lines: " $1 "  Words: " $2 "  Chars: " $3}'
    echo ""

    # 5. sort + uniq: count shell frequency
    echo "5. sort + uniq - Shell frequency in /etc/passwd:"
    awk -F: '{print $7}' /etc/passwd | sort | uniq -c | sort -rn | awk '{print "   " $1 " x " $2}' | head -6
    echo ""

    # 6. Combined pipeline: find + wc + sort
    echo "6. Combined pipeline - Largest files in /etc by line count:"
    find /etc -maxdepth 1 -type f 2>/dev/null | xargs wc -l 2>/dev/null | sort -rn | head -5 | awk '{printf "   %-6s lines  %s\n", $1, $2}'
    echo ""

    # 7. grep + wc: count ERROR entries in syslog if available
    echo "7. grep + wc - Count ERROR entries in /var/log/syslog:"
    if [ -r /var/log/syslog ]; then
        err=$(grep -ic "error" /var/log/syslog)
        echo "   ERROR entries found: $err"
    else
        echo "   /var/log/syslog not readable. Showing fallback on /etc/hosts:"
        cat /etc/hosts | grep -v "^#" | grep -v "^$" | wc -l | awk '{print "   Non-comment lines: " $1}'
    fi
    echo ""

    log_action "Pipes and filters demo completed"
    read -p "Press Enter to return to menu..."
}

# ============================================================
# MODULE 8 - EMAIL REPORT
# ============================================================
email_report() {
    show_header
    echo "--- Email Audit Report ---"
    echo ""

    init_reports_dir

    if [ ! -f "$REPORTS_DIR/$REPORT_FILE" ]; then
        echo "No audit report found."
        echo "Please run the File System Audit (Option 2) first."
        read -p "Press Enter to return to menu..."
        return
    fi

    if ! command -v mail > /dev/null 2>&1; then
        echo "The 'mail' command is not installed on this system."
        echo "To install:"
        echo "  Debian/Ubuntu : sudo apt install mailutils"
        echo "  RHEL/CentOS   : sudo yum install mailx"
        read -p "Press Enter to return to menu..."
        return
    fi

    read -p "Enter recipient email address: " RECIPIENT

    if [ -z "$RECIPIENT" ]; then
        echo "No email address entered. Cancelled."
        read -p "Press Enter to return to menu..."
        return
    fi

    SUBJECT="SHSA Audit Report - $(hostname) - $(date)"

    echo "Sending report to $RECIPIENT..."

    mail -s "$SUBJECT" "$RECIPIENT" < "$REPORTS_DIR/$REPORT_FILE" 2>> "$LOG_FILE"

    if [ $? -eq 0 ]; then
        echo "Email sent successfully to $RECIPIENT."
        log_action "Report emailed to $RECIPIENT"
    else
        echo "Failed to send email. Check $LOG_FILE for details."
        log_error "Email send failed to $RECIPIENT"
    fi
    echo ""

    read -p "Press Enter to return to menu..."
}

# ============================================================
# MODULE 9 - OPEN REPORT IN vi
# ============================================================
open_in_vi() {
    show_header
    echo "--- Open Report in vi ---"
    echo ""

    init_reports_dir

    if [ ! -f "$REPORTS_DIR/$REPORT_FILE" ]; then
        echo "No audit report found."
        echo "Please run the File System Audit (Option 2) first."
        read -p "Press Enter to return to menu..."
        return
    fi

    echo "Opening $REPORTS_DIR/$REPORT_FILE in vi..."
    echo "Tip: Press :q to quit  |  :wq to save and quit"
    sleep 1

    vi "$REPORTS_DIR/$REPORT_FILE" 2>> "$LOG_FILE"

    if [ $? -ne 0 ]; then
        echo "Could not open vi. Is it installed?"
        log_error "vi failed to open $REPORTS_DIR/$REPORT_FILE"
    fi

    read -p "Press Enter to return to menu..."
}

# ============================================================
# MODULE 10 - FULL SYSTEM SUMMARY
# ============================================================
full_system_summary() {
    show_header
    echo "--- Full System Summary ---"
    echo ""

    init_reports_dir

    SUMMARY_FILE="$REPORTS_DIR/summary_$(date '+%Y%m%d_%H%M%S').txt"

    # Create summary file using > (overwrite/create)
    echo "======================================" > "$SUMMARY_FILE"
    echo "SHSA Full System Summary" >> "$SUMMARY_FILE"
    echo "Host      : $(hostname)" >> "$SUMMARY_FILE"
    echo "User      : $(whoami)" >> "$SUMMARY_FILE"
    echo "Generated : $(date)" >> "$SUMMARY_FILE"
    echo "======================================" >> "$SUMMARY_FILE"
    echo "" >> "$SUMMARY_FILE"

    # for loop: check availability of critical commands
    echo "Critical Command Availability:"
    echo "--- Command Availability ---" >> "$SUMMARY_FILE"

    commands="bash grep awk sed find ps df du ping ssh"

    for cmd in $commands; do
        if command -v $cmd > /dev/null 2>&1; then
            echo "  [OK]    $cmd"
            echo "  [OK]    $cmd" >> "$SUMMARY_FILE"
        else
            echo "  [MISS]  $cmd - NOT FOUND"
            echo "  [MISS]  $cmd" >> "$SUMMARY_FILE"
        fi
    done
    echo ""
    echo "" >> "$SUMMARY_FILE"

    # while loop with break and continue: scan ports on localhost
    echo "Common Port Scan on localhost:"
    echo "--- Port Scan on localhost ---" >> "$SUMMARY_FILE"

    ports="22 80 443 3306 5432 8080"
    i=1

    for port in $ports; do
        # continue: skip if port is 0 (guard check)
        if [ "$port" -eq 0 ]; then
            continue
        fi

        if timeout 1 bash -c "echo > /dev/tcp/127.0.0.1/$port" 2>/dev/null; then
            echo "  Port $port : OPEN"
            echo "  Port $port : OPEN" >> "$SUMMARY_FILE"
        else
            echo "  Port $port : closed"
            echo "  Port $port : closed" >> "$SUMMARY_FILE"
        fi

        i=$((i + 1))

        # break: stop after all ports are checked
        if [ $i -gt 6 ]; then
            break
        fi
    done

    echo ""
    echo "" >> "$SUMMARY_FILE"
    echo "Summary saved to: $SUMMARY_FILE"
    log_action "Full system summary completed"
    read -p "Press Enter to return to menu..."
}

# ============================================================
# MAIN MENU
# ============================================================
menu() {
    while true; do
        show_header

        echo "1.  System Environment and Information"
        echo "2.  File System and Permissions Audit"
        echo "3.  Process Management"
        echo "4.  Network and Connectivity"
        echo "5.  Log File Analysis"
        echo "6.  Disk Usage Check"
        echo "7.  Pipes and Filters Demo"
        echo "8.  Email Audit Report"
        echo "9.  Open Report in vi"
        echo "10. Full System Summary"
        echo "11. Help"
        echo "0.  Exit"

        echo "------------------------------------------------------------"
        read -p "Choose option: " choice

        case $choice in
            1)  system_info ;;
            2)  filesystem_audit ;;
            3)  process_management ;;
            4)  network_check ;;
            5)  log_analysis ;;
            6)  disk_usage_check ;;
            7)  pipes_and_filters ;;
            8)  email_report ;;
            9)  open_in_vi ;;
            10) full_system_summary ;;
            11) show_help ;;
            0)
                echo "Exiting SHSA. Goodbye."
                if [ -f /tmp/shsa_bg.pid ]; then
                    rm -f /tmp/shsa_bg.pid
                fi
                exit 0
                ;;
            *)
                echo "Invalid option. Please choose between 0 and 11."
                sleep 1
                ;;
        esac

    done
}

# ============================================================
# ENTRY POINT
# ============================================================
init_reports_dir
log_action "SHSA started by $(whoami)"
menu
