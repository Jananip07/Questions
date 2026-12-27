# CTF – Secret Personality Quiz

A complete, responsive, dark cybersecurity-themed prank quiz web application built with **HTML5, CSS3, JavaScript, Java 17, Jakarta Servlet 6, JDBC, Maven, Apache Tomcat 10.1, and MySQL 8.0**.

No React, Angular, Vue, Node.js, or Python is used.

---

## Features

- **Dark Cyberpunk UI** — Neon cyan, purple, and electric blue gradients, glassmorphism cards, animated background orbs, subtle grid overlay, and responsive desktop/mobile layout.
- **Welcome & Explicit Consent** — Collects participant name and requires explicit consent before starting, informing participants that answers are saved in the owner's MySQL database.
- **Single-Question Flow (7 Questions)** — Progress bar, step dots, `Question X of 7`, smooth slide transitions, non-empty validation, Back/Next navigation keeping in-memory answers intact (no `localStorage` faking).
- **Funny Prank Reveal Screen** — Displays the exact surprise message with an animated `Reveal the result 😬` button. Only advances after `POST /api/submissions` succeeds in MySQL.
- **Final Prank Celebration Screen** — Displays `😎🔥 SUMMA ONNU ILLA! 💻⚡`, neon confetti `<canvas>` animation, the real MySQL submission ID & timestamp, and all 7 questions with the participant's actual answers.
- **Protected Admin Dashboard (`admin.html`)** — Server-side session authentication via environment variables (`CTF_ADMIN_USER`, `CTF_ADMIN_PASSWORD`), constant-time credential verification, failed-login rate limiting, live participant name search backed by `PreparedStatement`, responsive table, and individual submission detail modal.
- **Full UTF-8 (`utf8mb4`) Support** — Handles emojis and Tamil Unicode characters end-to-end.

---

## Project Structure

```text
ctf-prank/
├── database/
│   └── schema.sql
├── src/
│   └── main/
│       ├── java/
│       │   └── com/ctfprank/
│       │       ├── Database.java          # JDBC connection utility (env vars)
│       │       ├── JsonUtil.java          # Zero-dependency UTF-8 JSON parser/writer
│       │       ├── Submission.java        # Immutable submission record + JSON serializer
│       │       ├── Utf8Filter.java        # UTF-8 encoding & security headers filter
│       │       ├── SubmissionServlet.java # POST /api/submissions
│       │       ├── AdminAuthServlet.java  # POST /api/admin/login, logout & GET /api/admin/session
│       │       └── AdminServlet.java      # GET /api/admin/submissions & /{id}
│       └── webapp/
│           ├── index.html                 # Welcome, Quiz, Prank Reveal & Final screens
│           ├── admin.html                 # Admin login & dashboard
│           ├── css/
│           │   └── styles.css
│           ├── js/
│           │   ├── quiz.js
│           │   └── admin.js
│           └── WEB-INF/
│               └── web.xml                # Jakarta Servlet 6.0 descriptor
├── pom.xml
└── README.md
```

---

## Prerequisites

- **Java 17** (JDK)
- **Apache Maven 3.8+**
- **MySQL 8.0** (running locally on port `3306` or reachable remotely)
- **Apache Tomcat 10.1** (required for Jakarta Servlet 6.0 / `jakarta.servlet.*`; Tomcat 9.x uses `javax.servlet.*` and will not run this WAR)

---

## 1. Set Up the MySQL Database

Run `database/schema.sql` using MySQL Workbench or the MySQL CLI:

```powershell
& "C:\Program Files\MySQL\MySQL Server 8.0\bin\mysql.exe" -u root -p < "database\schema.sql"
```

This creates the `ctf_prank` database and `quiz_submissions` table with `utf8mb4_unicode_ci` collation and indexes on `participant_name` and `submitted_at`.

Verify it exists:

```sql
USE ctf_prank;
DESCRIBE quiz_submissions;
```

---

## 2. Configure Environment Variables (Required)

Never hardcode database or admin passwords in source files or JavaScript. Set these environment variables before starting Tomcat:

| Variable | Required | Default | Description |
| --- | --- | --- | --- |
| `CTF_DB_URL` | No | `jdbc:mysql://localhost:3306/ctf_prank?...utf8mb4...` | JDBC connection URL |
| `CTF_DB_USER` | No | `root` | MySQL username |
| `CTF_DB_PASSWORD` | **Yes** | — | MySQL password |
| `CTF_ADMIN_USER` | **Yes** | — | Admin dashboard username |
| `CTF_ADMIN_PASSWORD` | **Yes** | — | Admin dashboard password |

### Windows (PowerShell for current session)

```powershell
$env:CTF_DB_URL = "jdbc:mysql://localhost:3306/ctf_prank?useUnicode=true&characterEncoding=UTF-8&connectionCollation=utf8mb4_unicode_ci&serverTimezone=UTC&useSSL=false&allowPublicKeyRetrieval=true"
$env:CTF_DB_USER = "root"
$env:CTF_DB_PASSWORD = "YOUR_MYSQL_PASSWORD"
$env:CTF_ADMIN_USER = "admin"
$env:CTF_ADMIN_PASSWORD = "YOUR_STRONG_ADMIN_PASSWORD"
```

### Recommended: Tomcat `setenv.bat`

Create `<TOMCAT_10_1_HOME>\bin\setenv.bat`:

```bat
@echo off
set "CTF_DB_USER=root"
set "CTF_DB_PASSWORD=YOUR_MYSQL_PASSWORD"
set "CTF_ADMIN_USER=admin"
set "CTF_ADMIN_PASSWORD=YOUR_STRONG_ADMIN_PASSWORD"
```

*(On Linux/macOS, create `<TOMCAT_10_1_HOME>/bin/setenv.sh` with `export` statements and `chmod +x setenv.sh`.)*

---

## 3. Build with Maven

From the `ctf-prank/` directory:

```powershell
mvn clean package
```

*(If `mvn` is not on your `PATH`, use your installed Maven binary, e.g.:)*

```powershell
& "C:\path\to\maven\bin\mvn.cmd" clean package
```

This outputs:

```text
target\ctf-prank.war
```

---

## 4. Deploy & Run on Apache Tomcat 10.1

1. Copy `target\ctf-prank.war` into `<TOMCAT_10_1_HOME>\webapps\`.
2. Ensure the environment variables above are set (or configured in `bin\setenv.bat`).
3. Start Tomcat 10.1:

```powershell
<TOMCAT_10_1_HOME>\bin\startup.bat
```

4. Open in your browser:
   - **Quiz:** `http://localhost:8080/ctf-prank/`
   - **Admin Dashboard:** `http://localhost:8080/ctf-prank/admin.html`

*(To serve at the root URL `http://localhost:8080/`, rename the WAR to `ROOT.war` before starting Tomcat.)*

---

## 5. API Reference

| Method | Endpoint | Auth | Description |
| --- | --- | --- | --- |
| `POST` | `/api/submissions` | Public | Validates consent + all 8 fields and inserts into `quiz_submissions` via `PreparedStatement`. Returns `201 Created` with generated `id` and `submittedAt`. |
| `GET` | `/api/admin/session` | Public | Reports whether the caller is authenticated and whether admin env vars are configured. |
| `POST` | `/api/admin/login` | Public | Verifies `username` & `password` (constant-time SHA-256 comparison) and starts an `HttpOnly` session. |
| `POST` | `/api/admin/logout` | Session | Invalidates the current admin session. |
| `GET` | `/api/admin/submissions` | Admin | Returns all submissions ordered newest first. Supports `?q=<name>` search using SQL `LIKE` with `PreparedStatement`. |
| `GET` | `/api/admin/submissions/{id}` | Admin | Returns a single submission by primary key `id`. |

Both **cookie-based sessions** (used by `admin.html`) and **HTTP Basic Auth** are accepted on `/api/admin/submissions`.

---

## 6. Quick API Verification (curl)

```powershell
# 1. Submit a test entry (with Tamil text + emojis)
curl.exe -X POST "http://localhost:8080/ctf-prank/api/submissions" `
  -H "Content-Type: application/json; charset=UTF-8" `
  -d '{"participantName":"Test தமிழ் 😎","consent":true,"favouritePerson":"Amma ❤️","favouriteFood":"Biryani 🍗","bestFriend":"Karthi","dreamDestination":"Japan","secretTalent":"Speed sleeping","irritatingPerson":"Alarm clock","biggestDream":"Build awesome software"}'

# 2. Verify admin endpoint rejects unauthenticated calls (expects 401)
curl.exe -i "http://localhost:8080/ctf-prank/api/admin/submissions"

# 3. Verify authenticated admin read (expects 200)
curl.exe -u "admin:YOUR_STRONG_ADMIN_PASSWORD" "http://localhost:8080/ctf-prank/api/admin/submissions"
```

---

## 7. Security Notes

- All SQL queries use JDBC `PreparedStatement` (and escaped `LIKE` wildcards for search).
- All user-supplied values rendered in the DOM use `textContent` (preventing XSS).
- No database or admin passwords exist in source code or frontend JS.
- Missing `CTF_DB_PASSWORD`, `CTF_ADMIN_USER`, or `CTF_ADMIN_PASSWORD` fail closed with `503 Service Unavailable`.
- Session IDs are regenerated on login (`changeSessionId()`), cookies are `HttpOnly`, and failed logins are rate-limited per IP.
