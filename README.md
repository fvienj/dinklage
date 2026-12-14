# Dinklage: Pickleball Court Monitoring & Reservation System
**IT311: Information Assurance and Security (Performance Innovative Task)**  
**Section:** IT3R4 | **Team:** AmaSing Software Developer Group

## Overview & Implemented Security Features
We built the security foundation first using a pure **PHP + MySQL (Laragon)** stack and integrated all 8 security features into the pickleball court monitoring and reservation system:
- [x] **Feature 1 - Secure Login:** Salted password hashing using `password_hash(..., PASSWORD_DEFAULT)` (`bcrypt`) and `password_verify()`, plus `session_regenerate_id(true)` on login.
- [x] **Feature 2 - Password Rules & Lockout:** Enforces 12+ characters, uppercase, lowercase, number, and symbol rules; locks accounts for 15 minutes after 3 failed login attempts.
- [x] **Feature 3 - Role-Based Access Control (RBAC):** Separates `Admin`, `Staff`, and `Player` access levels via PHP sessions (`$_SESSION['role']`) and keeps public sign-ups locked to `Player`.
- [x] **Feature 4 - Audit Log:** Logs all logins, bookings, edits, deletes, and security actions with timestamps, category filters, and `SUCCESS`/`FAILED` badges (Admin-only view).
- [x] **Feature 5 - Intrusion Alert:** Flags 3 or more failed login attempts within 15 minutes and lets Admins lock the targeted account for 24 hours or dismiss the alert.
- [x] **Feature 6 - AES Encryption:** Encrypts player mobile numbers and notes (`contact_encrypted`, `notes_encrypted`) using **AES-256-GCM** with `secret_key.php` excluded via `.gitignore`.
- [x] **Feature 7 - Backup & Restore:** Admin-only `.sql` database backup creation and restore via `backups_storage/backups.php`, with every action logged in `audit_logs`.
- [x] **Feature 8 - Input Validation & SQL Injection:** Uses parameterized `mysqli` prepared statements (`bind_param`), regex checks, `htmlspecialchars()`, `FOR UPDATE` slot locking, and **HMAC-SHA256** booking verification codes.
- [x] **Court Reservation Module:** Has a functioning 5-day court schedule, multi-hour slot picker (`Best Match`), booking code verification, and Staff/Admin court status toggles.

---

## How to Set Up Locally (Laragon)
1. Clone or extract this repository into `C:\laragon\www\dinklage`.
2. Open **Laragon** and click **Start All** (Apache & MySQL).
3. Open **HeidiSQL** (click **Database** in Laragon), open `SQL/Tables.sql` (or the included `.sql` dump), and run the query inside to create `dinklage_db`.
4. Check `db.php` and make sure `$pass` matches your local Laragon MySQL password (`""` by default).
5. Open `http://dinklage.test` (or `http://localhost/dinklage`) in your browser.

---

## Test Accounts
Use these pre-configured demo accounts after importing the database (or promote registered accounts using the SQL snippet below):

| Role | Email | Password | Access Scope |
| :--- | :--- | :--- | :--- |
| **Admin** | `admin@dinklage.test` | `DinklageAdmin@2026` | Full access: Audit Log, Intrusion Alerts, Backups, All Bookings, Court Status |
| **Staff** | `staff@dinklage.test` | `DinklageStaff@2026` | Operational access: Verify Booking Codes, All Bookings, Court Status |
| **Player** | `player@dinklage.test` | `DinklagePlayer@2026` | Standard access: Book Courts, View/Cancel Own Bookings |

*(Note:To promote any newly registered account to Admin or Staff, run this in **HeidiSQL**:)*
```sql
USE dinklage_db;
UPDATE users SET role_id = 1 WHERE email = 'your-admin@email.com';
UPDATE users SET role_id = 2 WHERE email = 'your-staff@email.com';
