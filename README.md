# 🛡️ System Health and Security Auditor (SHSA)

A **menu-driven Bash script** for auditing **system health, security, file permissions, processes, network connectivity, logs, and disk usage** on Linux systems.

Developed as a **Group Six Project**, SHSA automates common Linux administration and security checks through an easy-to-use terminal interface.

---

## 📌 Features

SHSA provides the following modules:

### 1. System Environment and Information
Displays:
- current user
- home directory
- shell environment
- uptime
- hostname
- kernel version
- memory usage
- PATH variable

---

### 2. File System and Permissions Audit
Audits selected directories for:
- insecure `777` permission files
- world-writable directories
- `.log` files
- temporary files
- permission-related risks

Generates:
```text
reports/audit_report.txt
