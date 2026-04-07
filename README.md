# FedCompress — Improved Django Image Compression System

## What Was Improved

### 1. High-Quality Lossless Decompression
**Problem:** Original system used JPEG for all compression → quality loss on decompress.

**Solution:** Adaptive compression strategy in `compressor/image_utils.py`:
| Target Size | Strategy | Quality |
|------------|----------|---------|
| ≥ 200 KB | WebP Lossless | SSIM = 1.0 |
| 50–199 KB | PNG Lossless | SSIM = 1.0 |
| < 50 KB | JPEG (quality-stepped) | SSIM ≈ 0.85–0.98 |

**Decompression always returns `original_data` first** — byte-for-byte identical, SSIM = 1.0.

SSIM and PSNR are computed and stored in the database at compression time.

---

### 2. System Architecture Page
New page at `/system-architecture/` showing the full system:
- Hospital CT Scanner → Upload API
- Django Backend → ML Pipeline
- PostgreSQL BYTEA storage
- Admin + User Dashboards

---

### 3. PostgreSQL Image Visibility
New page at `/db-images/` showing all stored images with:
- Original vs compressed sizes
- SSIM / PSNR quality scores
- Compression type (lossless/jpeg)
- Download original button

---

## Project Structure

```
fedcompress2_modified/
├── compressor/
│   ├── models.py          ← CompressedImage + UserProfile + PipelineJob
│   ├── views.py           ← All views (improved compress/decompress + new pages)
│   ├── admin.py           ← Admin with SSIM/PSNR columns + recalc action
│   ├── urls.py            ← All routes including new /system-architecture/ /db-images/
│   ├── image_utils.py     ← NEW: adaptive compression + quality metrics
│   ├── ml/pipeline.py     ← ML pipeline (CNN + BiGRU + Federated)
│   ├── migrations/
│   │   ├── 0001_initial.py
│   │   ├── 0002_compressedimage.py
│   │   ├── 0003_compressedimage_original_data.py
│   │   └── 0004_add_quality_and_metadata_fields.py  ← NEW
│   └── templates/compressor/
│       ├── base.html          ← Updated navbar with DB Store + Architecture links
│       ├── dashboard.html     ← Shows SSIM/PSNR + compression type
│       ├── my_images.html     ← Shows SSIM/PSNR per image card
│       ├── db_images.html     ← NEW: PostgreSQL visibility table
│       ├── system_architecture.html ← NEW: Full architecture diagram
│       ├── admin_dash.html
│       ├── pipeline.html
│       ├── login.html
│       ├── register.html
│       └── job_detail.html
├── fedcompress/
│   ├── settings.py        ← Updated with LOGGING config
│   └── urls.py
├── requirements.txt
└── SQL_VERIFICATION.sql   ← PostgreSQL queries to verify image storage
```

---

## Setup & Run

### 1. Install dependencies
```bash
pip install -r requirements.txt
```

### 2. Configure PostgreSQL
```bash
createdb fedcompress_db
createuser fedcompress_user
psql -c "ALTER USER fedcompress_user WITH PASSWORD '1234';"
psql -c "GRANT ALL PRIVILEGES ON DATABASE fedcompress_db TO fedcompress_user;"
```

### 3. Run migrations
```bash
python manage.py migrate
```

### 4. Create superuser
```bash
python manage.py createsuperuser
```

### 5. Start server
```bash
python manage.py runserver
```

---

## New URL Routes

| URL | View | Description |
|-----|------|-------------|
| `/system-architecture/` | `system_architecture_view` | Full system diagram |
| `/db-images/` | `db_images_view` | PostgreSQL image table |
| `/compress/` | `compress_image_view` | JSON API (improved) |
| `/compress-to-kb/` | `compress_to_kb` | Form upload (improved) |
| `/my-images/decompress/<pk>/` | `decompress_from_db` | Returns exact original |

---

## Verify PostgreSQL Storage

Use `SQL_VERIFICATION.sql` in psql or pgAdmin:
```sql
SELECT id, original_name,
       pg_size_pretty(original_size) AS original,
       pg_size_pretty(compressed_size) AS compressed,
       compression_type, ssim_score, psnr_score
FROM compressor_compressedimage
ORDER BY uploaded_at DESC;
```

---

## Quality Metric Reference

| Metric | Excellent | Good | Acceptable |
|--------|-----------|------|------------|
| SSIM | ≥ 0.99 | ≥ 0.95 | ≥ 0.90 |
| PSNR | ≥ 40 dB | ≥ 35 dB | ≥ 30 dB |

When `original_data` is stored (always): SSIM = 1.0, PSNR = ∞ (decompression is lossless).
