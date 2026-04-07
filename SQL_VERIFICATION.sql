-- ══════════════════════════════════════════════════════════════════════
-- FedCompress — PostgreSQL Verification Queries
-- Run these in psql or pgAdmin to verify image storage
-- ══════════════════════════════════════════════════════════════════════

-- 1. List all stored images with sizes and quality metrics
SELECT
    id,
    original_name,
    original_format,
    original_dimensions,
    pg_size_pretty(original_size)    AS original_size,
    pg_size_pretty(compressed_size)  AS compressed_size,
    ROUND((1 - compressed_size::numeric / NULLIF(original_size,0)) * 100, 2) AS pct_saved,
    compression_type,
    ROUND(ssim_score::numeric, 4)    AS ssim,
    ROUND(psnr_score::numeric, 2)    AS psnr_db,
    status,
    uploaded_at
FROM compressor_compressedimage
ORDER BY uploaded_at DESC
LIMIT 50;

-- 2. Verify BYTEA storage: check original_data column exists and has data
SELECT
    id,
    original_name,
    CASE WHEN original_data IS NOT NULL THEN 'stored ✓' ELSE 'missing ✗' END AS original_data_status,
    CASE WHEN compressed_data IS NOT NULL THEN 'stored ✓' ELSE 'missing ✗' END AS compressed_data_status,
    octet_length(original_data)    AS original_bytes,
    octet_length(compressed_data)  AS compressed_bytes
FROM compressor_compressedimage
ORDER BY id DESC
LIMIT 20;

-- 3. Compression type distribution
SELECT
    compression_type,
    COUNT(*)                                            AS count,
    ROUND(AVG(ssim_score)::numeric, 4)                 AS avg_ssim,
    ROUND(AVG(psnr_score)::numeric, 2)                 AS avg_psnr_db,
    ROUND(AVG((1 - compressed_size::numeric / NULLIF(original_size,0)) * 100), 2) AS avg_pct_saved
FROM compressor_compressedimage
GROUP BY compression_type
ORDER BY avg_ssim DESC;

-- 4. Total storage usage
SELECT
    COUNT(*)                                            AS total_records,
    pg_size_pretty(SUM(original_size))                 AS total_original,
    pg_size_pretty(SUM(compressed_size))               AS total_compressed,
    pg_size_pretty(SUM(original_size) - SUM(compressed_size)) AS total_saved,
    ROUND(AVG(ssim_score)::numeric, 4)                 AS avg_ssim,
    ROUND(AVG(psnr_score)::numeric, 2)                 AS avg_psnr_db
FROM compressor_compressedimage;

-- 5. Check table schema in PostgreSQL
SELECT
    column_name,
    data_type,
    character_maximum_length,
    is_nullable
FROM information_schema.columns
WHERE table_name = 'compressor_compressedimage'
ORDER BY ordinal_position;

-- 6. Pipeline jobs summary
SELECT
    id,
    original_name,
    status,
    ROUND(cnn_accuracy::numeric, 2)    AS cnn_acc,
    ROUND(bigru_accuracy::numeric, 2)  AS bigru_acc,
    ROUND(hybrid_accuracy::numeric, 2) AS hybrid_acc,
    ROUND(global_accuracy::numeric, 2) AS global_acc,
    ROUND(ssim_score::numeric, 4)      AS ssim,
    ROUND(psnr_score::numeric, 2)      AS psnr_db,
    created_at
FROM compressor_pipelinejob
ORDER BY created_at DESC
LIMIT 20;

-- 7. User activity summary
SELECT
    u.username,
    COUNT(ci.id)                            AS images_compressed,
    ROUND(AVG(ci.ssim_score)::numeric, 4)   AS avg_ssim,
    pg_size_pretty(SUM(ci.original_size))   AS total_original,
    pg_size_pretty(SUM(ci.compressed_size)) AS total_compressed
FROM auth_user u
LEFT JOIN compressor_compressedimage ci ON ci.user_id = u.id
GROUP BY u.username
ORDER BY images_compressed DESC;
