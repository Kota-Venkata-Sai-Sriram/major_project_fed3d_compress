# FedCompress — Setup Guide

## Quick Start (SQLite — no setup needed)

```bash
pip install -r requirements.txt
python manage.py migrate
python manage.py createsuperuser
python manage.py runserver
```

---

## PostgreSQL Setup (Recommended)

### 1. Install PostgreSQL
```bash
# Windows: Download from https://www.postgresql.org/download/windows/
# Ubuntu: sudo apt install postgresql postgresql-contrib
```

### 2. Create database and user
```bash
psql -U postgres
CREATE DATABASE fedcompress_db;
CREATE USER fedcompress_user WITH PASSWORD 'fedcompress_pass';
GRANT ALL PRIVILEGES ON DATABASE fedcompress_db TO fedcompress_user;
\q
```

### 3. Install psycopg2
```bash
pip install psycopg2-binary
```

### 4. Run migrations
```bash
python manage.py migrate
python manage.py createsuperuser
python manage.py runserver
```

---

## Groq API Key (for Admin CT Analysis)

1. Go to https://console.groq.com
2. Create a free account
3. Generate an API key (starts with `gsk_...`)
4. Open `fedcompress/settings.py`
5. Replace: `GROQ_API_KEY = 'gsk_your_groq_api_key_here'`
   With your real key

---

## How the Compress → DB → Decompress Flow Works

1. **User** goes to `/pipeline/`
2. Scrolls to **CT Scan Heart Image Compressor** section
3. Uploads any image (JPEG/PNG)
4. Chooses target KB (1–50 KB) using pills or slider
5. Clicks **Compress to Target KB**
6. Image is compressed and **automatically saved to PostgreSQL** as binary data
7. User clicks **Download Compressed (KB)** — gets the small file

### To Decompress:
1. Go to `/my-images/` (nav: 🗄️ My Images)
2. Find the compressed image card
3. Click **🔓 Decompress → MB**
4. Image is upscaled from the DB binary → stored back in DB as PNG
5. Click **⬆ Download MB** — gets the full-size image

---

## Environment Variables (optional)

```bash
USE_SQLITE=true          # Force SQLite (skip PostgreSQL)
DB_NAME=fedcompress_db
DB_USER=fedcompress_user
DB_PASSWORD=your_password
DB_HOST=localhost
DB_PORT=5432
GROQ_API_KEY=gsk_...
```
