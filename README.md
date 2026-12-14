# Dinklage: Pickleball Court Monitoring & Reservation System
**IT311: Information Assurance and Security (Performance Innovative Task)**  
**Team:** AmaSing Software Developer Group

## Current Status (Completed)
We built the security foundation first using a pure **PHP + MySQL (Laragon)** stack and integrated all 8 security features into the court reservation system:
- [x] **Feature 1 - Secure Login:** Salted password hashing using `password_hash(..., PASSWORD_DEFAULT)` (`bcrypt`) and `password_verify()`, plus `session_regenerate_id(true)` on login.
- [x] **Feature 2 - Password Rules & Lockout:** Enforces 12+ characters, uppercase, lowercase, number, and symbol rules; locks accounts for 15 minutes after 3 failed login attempts.
- [x] **Feature 3 - Role-Based Access Control (RBAC):** Separates `Admin`, `Staff`, and `Player` access levels via PHP sessions (`$_SESSION['role']`) and keeps public sign-ups locked to `Player`.
- [x] **Feature 4 - Audit Log:** Logs all logins, bookings, edits, deletes, and security actions with timestamps, category filters, and `SUCCESS`/`FAILED` badges (Admin-only view).
- [x] **Feature 5 - Intrusion Alert:** Flags 3 or more failed login attempts within 15 minutes and lets Admins lock the account for 24 hours or dismiss the alert.
- [x] **Feature 6 - AES Encryption:** Encrypts player mobile numbers and notes (`contact_encrypted`, `notes_encrypted`) using **AES-256-GCM** with `secret_key.php` excluded via `.gitignore`.
- [x] **Feature 7 - Backup & Restore:** Admin-only `.sql` database backup creation and restore via `backups_storage/backups.php`, with every action logged in `audit_logs`.
- [x] **Feature 8 - Input Validation & SQL Injection:** Uses parameterized `mysqli` prepared statements (`bind_param`), regex checks, `htmlspecialchars()`, `FOR UPDATE` slot locking, and **HMAC-SHA256** booking verification codes.
- [x] **Court Reservation Module:** Has a functioning 5-day court schedule, multi-hour slot picker, booking code verification, and Staff/Admin court status toggles.

---

## How to Set Up Locally (Laragon)
1. Clone or extract this repository into `C:\laragon\www\dinklage`.
2. Open **Laragon** and click **Start All** (Apache & MySQL).
3. Open **HeidiSQL** (click **Database** in Laragon), open `SQL/Tables.sql`, and run the query inside to create `dinklage_db`.
4. Open `http://dinklage.test` (or `http://localhost/dinklage`) and register accounts in `register.php` (new accounts default to `Player`).
5. To create `Admin` or `Staff` test accounts, run this in **HeidiSQL** after registering them:
   ```sql
   USE dinklage_db;
   UPDATE users SET role_id = 1 WHERE email = 'your-admin@email.com';
   UPDATE users SET role_id = 2 WHERE email = 'your-staff@email.com';


## Current Database ERD (12/5/2026)
![Project Screenshot](images/database.png)

## Current Web UI (12/5/2026)
![Project Screenshot](images/index.jpeg)
![Project Screenshot](images/login.jpeg)
![Project Screenshot](images/register.jpeg)
![Project Screenshot](images/audit.jpeg)
