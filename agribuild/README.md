# AgriBuild Rental
## An Online Machinery & Skilled Labor Rental Marketplace

**CVR College of Engineering — Dept. of CSE (Data Science)**
**B.Tech III Year II Semester — Industry Oriented Mini Project**
**Group C5 | Guide: Dr. Shaik Janbhasha**

---

## ✨ What's New in v6 — Location-Based "Near Me" Feature

### Overview
v6 adds GPS-powered discovery of nearby machines and workers. Users can now find resources closest to their physical location using the browser's Geolocation API, an interactive Leaflet.js map, and a Haversine-distance calculation engine on the backend.

### New Files
| File | Purpose |
|------|---------|
| `servlet/NearbyServlet.java` | Handles `/nearby` — serves the map page and a JSON API (`?lat=&lng=&radius=&type=`) |
| `webapp/nearby.jsp` | Interactive Leaflet map with distance-sorted cards, radius slider, type & category filters |
| `sql/migration_v6_location.sql` | **Run this once** on an existing v5 DB to add `latitude`/`longitude` columns |

### Modified Files
| File | Change |
|------|--------|
| `model/Machine.java` | Added `latitude`, `longitude`, `distanceKm` fields + getters/setters |
| `model/Worker.java` | Same additions as Machine |
| `dao/MachineDAO.java` | `getNearby()`, `updateCoordinates()`, `haversine()` methods; `addMachine` & `updateMachine` persist coords |
| `dao/WorkerDAO.java` | `getNearby()`, `updateCoordinates()` methods; `createProfile` & `updateProfile` persist coords |
| `servlet/MachineServlet.java` | Reads `latitude`/`longitude` POST params and stores them |
| `servlet/WorkerServlet.java` | Same as MachineServlet |
| `webapp/machine_form.jsp` | Added Lat/Lng input fields + "📍 Detect GPS" button |
| `webapp/worker_form.jsp` | Same as machine_form |
| `webapp/machines.jsp` | Added "📍 Use My Location" (fills city name) and "🗺️ Map View" buttons |
| `webapp/workers.jsp` | Same as machines.jsp |
| `webapp/dashboard_client.jsp` | Added "📍 Near Me" nav button + promotional card |
| `webapp/WEB-INF/web.xml` | Registered `NearbyServlet` at `/nearby` |
| `sql/schema.sql` | `latitude`/`longitude` columns added to `machines` & `workers`; seed data includes sample coords |

### Setup for v6 (fresh install)
Use `sql/schema.sql` — the latitude/longitude columns are already included.

### Upgrading from v5
Run **only** `sql/migration_v6_location.sql` against your existing database — it adds the two columns and seeds coordinates for the demo rows.

### How It Works
1. Client opens **Near Me** (`/nearby`) or clicks "📍 Near Me" from the dashboard.
2. Browser Geolocation API obtains the user's GPS coordinates (requires HTTPS or localhost).
3. An AJAX call hits `/nearby?lat=…&lng=…&radius=50&type=ALL`.
4. `NearbyServlet` calls `MachineDAO.getNearby()` / `WorkerDAO.getNearby()`, which compute the Haversine distance for every available record and return those within the radius, sorted nearest-first.
5. Results render as map pins (🚜 green / 👷 amber) and distance-sorted cards with Book/Hire buttons.
6. Owners/Workers set their coordinates via the "📍 Detect GPS" button on the Add/Edit form.

---

## Project Structure

```
agribuild-rental/
├── pom.xml                          ← Maven build file
├── sql/
│   └── schema.sql                   ← Oracle DB schema + sample data
└── src/main/
    ├── java/com/agribuild/
    │   ├── model/                   ← POJOs: User, Machine, Worker, Booking
    │   ├── dao/                     ← DB logic: UserDAO, MachineDAO, WorkerDAO, BookingDAO
    │   ├── servlet/                 ← Servlets: Register, Login, Machine, Worker, Booking, Dashboard, Profile
    │   └── util/
    │       └── DBConnection.java    ← Oracle JDBC connection utility
    └── webapp/
        ├── WEB-INF/
        │   ├── web.xml              ← Servlet mappings & DB config
        │   ├── header.jsp           ← Shared navbar fragment
        │   └── footer.jsp           ← Shared footer fragment
        ├── css/style.css
        ├── js/main.js
        ├── index.jsp                ← Landing page
        ├── login.jsp
        ├── register.jsp
        ├── machines.jsp             ← Browse/search machines
        ├── machine_detail.jsp
        ├── machine_form.jsp         ← Add/edit machine
        ├── workers.jsp              ← Browse/search workers
        ├── worker_detail.jsp
        ├── worker_form.jsp          ← Create/edit worker profile
        ├── booking_form.jsp
        ├── dashboard_client.jsp
        ├── dashboard_owner.jsp
        ├── dashboard_worker.jsp
        ├── profile.jsp
        └── error.jsp
```

---

## Prerequisites

| Tool | Version |
|------|---------|
| JDK  | 11 or above |
| Apache Tomcat | 10.x (Jakarta EE 9+) |
| Oracle Database | 11g XE / 19c / 21c |
| Maven | 3.6+ |
| Eclipse IDE | 2022+ (optional) |

---

## Setup Instructions

### Step 1 — Oracle Database

1. Open **Oracle SQL Developer** or **SQL*Plus**
2. Create a user/schema:
   ```sql
   CREATE USER agribuild IDENTIFIED BY agribuild123;
   GRANT CONNECT, RESOURCE, CREATE SESSION TO agribuild;
   ```
3. Run the schema file:
   ```
   sql/schema.sql
   ```
   This creates all 4 tables and inserts sample data.

---

### Step 2 — Add Oracle JDBC Driver

Oracle's JDBC driver (`ojdbc8.jar`) **cannot be distributed via Maven** due to licensing.

1. Download from: https://www.oracle.com/database/technologies/appdev/jdbc-downloads.html
2. Copy `ojdbc8.jar` to:
   ```
   src/main/webapp/WEB-INF/lib/ojdbc8.jar
   ```

---

### Step 3 — Configure DB Connection

Edit `src/main/webapp/WEB-INF/web.xml` and update these three values:

```xml
<context-param>
    <param-name>db.url</param-name>
    <param-value>jdbc:oracle:thin:@localhost:1521:xe</param-value>  <!-- your Oracle SID -->
</context-param>
<context-param>
    <param-name>db.user</param-name>
    <param-value>agribuild</param-value>
</context-param>
<context-param>
    <param-name>db.password</param-name>
    <param-value>agribuild123</param-value>
</context-param>
```

Common Oracle URLs:
- XE local: `jdbc:oracle:thin:@localhost:1521:xe`
- Service name: `jdbc:oracle:thin:@localhost:1521/XEPDB1`

---

### Step 4 — Build with Maven

```bash
cd agribuild-rental
mvn clean package
```

This generates `target/agribuild-rental.war`

---

### Step 5 — Deploy to Tomcat

**Option A — Copy WAR:**
```bash
cp target/agribuild-rental.war <TOMCAT_HOME>/webapps/
```
Start Tomcat and visit: http://localhost:8080/agribuild-rental/

**Option B — Eclipse:**
1. Import as Maven Project
2. Right-click → Run As → Run on Server
3. Choose Apache Tomcat 10.x

---

## Application Modules

| Module | Description |
|--------|-------------|
| User Registration & Login | 3 roles: Client, Owner, Worker |
| Search & Browse | Filter machines/workers by keyword & location |
| Machine Management | Owners can add, edit, delete, update availability |
| Worker Profile | Workers create/update skill profile |
| Booking System | Clients book machines or workers with date range & cost calc |
| Booking Status Flow | PENDING → CONFIRMED → IN_PROGRESS → COMPLETED / CANCELLED |
| Dashboard (per role) | Personalized views for Client, Owner, Worker |
| Profile Management | Edit name, phone, location |

---

## Sample Login Credentials (after running schema.sql)

| Role | Email | Password |
|------|-------|----------|
| Client | ravi@agribuild.com | password123 |
| Owner | suresh@agribuild.com | password123 |
| Worker | lakshmi@agribuild.com | password123 |

---

## Tech Stack

- **Frontend:** HTML5, CSS3, JavaScript, JSP (Jakarta Server Pages), JSTL
- **Backend:** Java Servlets (Jakarta EE 9)
- **Database:** Oracle SQL with JDBC
- **Server:** Apache Tomcat 10.x
- **Build:** Apache Maven
- **IDE:** Eclipse

---

## Notes for Production

- Replace plain-text password storage with BCrypt hashing
- Add input sanitization to prevent SQL injection (PreparedStatements already used)
- Add file upload for machine images
- Add email notifications on booking confirmation
