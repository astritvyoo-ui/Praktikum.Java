-- 1. TABEL PENGGUNA
CREATE TABLE pengguna (
    id_pengguna SERIAL PRIMARY KEY,
    nama VARCHAR(100) NOT NULL,
    email VARCHAR(100) UNIQUE NOT NULL,
    password VARCHAR(255) NOT NULL,
    no_telepon VARCHAR(20)
);

-- 2. TABEL ORGANISASI
CREATE TABLE organisasi (
    id_organisasi SERIAL PRIMARY KEY,
    nama_organisasi VARCHAR(100) NOT NULL,
    deskripsi TEXT,
    email VARCHAR(100),
    no_telepon VARCHAR(20)
);

-- 3. TABEL KATEGORI ACARA
CREATE TABLE kategori_acara (
    id_kategori SERIAL PRIMARY KEY,
    nama_kategori VARCHAR(50) UNIQUE NOT NULL
);

-- 4. TABEL LOKASI
CREATE TABLE lokasi (
    id_lokasi SERIAL PRIMARY KEY,
    nama_lokasi VARCHAR(100) NOT NULL,
    alamat TEXT NOT NULL,
    kota VARCHAR(100)
);

-- 5. TABEL ACARA
CREATE TABLE acara (
    id_acara SERIAL PRIMARY KEY,
    id_organisasi INT NOT NULL,
    id_kategori INT NOT NULL,
    id_lokasi INT NOT NULL,
    nama_acara VARCHAR(150) NOT NULL,
    deskripsi TEXT,
    tanggal_acara DATE NOT NULL,
    waktu_mulai TIME,
    waktu_selesai TIME,
    status_acara VARCHAR(20) DEFAULT 'aktif',

    CONSTRAINT fk_acara_organisasi
        FOREIGN KEY (id_organisasi)
        REFERENCES organisasi(id_organisasi),

    CONSTRAINT fk_acara_kategori
        FOREIGN KEY (id_kategori)
        REFERENCES kategori_acara(id_kategori),

    CONSTRAINT fk_acara_lokasi
        FOREIGN KEY (id_lokasi)
        REFERENCES lokasi(id_lokasi),

    CONSTRAINT cek_status_acara
        CHECK (status_acara IN ('aktif', 'selesai', 'dibatalkan')),

    CONSTRAINT cek_waktu_acara
        CHECK (
            waktu_selesai IS NULL
            OR waktu_mulai IS NULL
            OR waktu_selesai > waktu_mulai
        )
);

-- 6. TABEL TIKET
CREATE TABLE tiket (
    id_tiket SERIAL PRIMARY KEY,
    id_acara INT NOT NULL,
    nama_tiket VARCHAR(50) NOT NULL,
    harga NUMERIC(12,2) NOT NULL,
    kuota INT NOT NULL,

    CONSTRAINT fk_tiket_acara
        FOREIGN KEY (id_acara)
        REFERENCES acara(id_acara),

    CONSTRAINT cek_harga_tiket
        CHECK (harga >= 0),

    CONSTRAINT cek_kuota_tiket
        CHECK (kuota >= 0),

    CONSTRAINT unik_jenis_tiket
        UNIQUE (id_acara, nama_tiket)
);

-- 7. TABEL PEMESANAN
CREATE TABLE pemesanan (
    id_pemesanan SERIAL PRIMARY KEY,
    id_pengguna INT NOT NULL,
    id_tiket INT NOT NULL,
    tanggal_pemesanan TIMESTAMP DEFAULT CURRENT_TIMESTAMP,
    jumlah_tiket INT NOT NULL,
    total_harga NUMERIC(12,2) NOT NULL,
    status_pemesanan VARCHAR(20) DEFAULT 'menunggu',

    CONSTRAINT fk_pemesanan_pengguna
        FOREIGN KEY (id_pengguna)
        REFERENCES pengguna(id_pengguna),

    CONSTRAINT fk_pemesanan_tiket
        FOREIGN KEY (id_tiket)
        REFERENCES tiket(id_tiket),

    CONSTRAINT cek_jumlah_tiket
        CHECK (jumlah_tiket > 0),

    CONSTRAINT cek_total_harga
        CHECK (total_harga >= 0),

    CONSTRAINT cek_status_pemesanan
        CHECK (
            status_pemesanan IN ('menunggu', 'dibayar', 'dibatalkan')
        )
);

-- 8. TABEL PEMBAYARAN
CREATE TABLE pembayaran (
    id_pembayaran SERIAL PRIMARY KEY,
    id_pemesanan INT NOT NULL UNIQUE,
    metode_pembayaran VARCHAR(50) NOT NULL,
    tanggal_pembayaran TIMESTAMP,
    jumlah_pembayaran NUMERIC(12,2) NOT NULL,
    status_pembayaran VARCHAR(20) DEFAULT 'menunggu',

    CONSTRAINT fk_pembayaran_pemesanan
        FOREIGN KEY (id_pemesanan)
        REFERENCES pemesanan(id_pemesanan),

    CONSTRAINT cek_jumlah_pembayaran
        CHECK (jumlah_pembayaran >= 0),

    CONSTRAINT cek_status_pembayaran
        CHECK (
            status_pembayaran IN ('menunggu', 'berhasil', 'gagal')
        )
);

BEGIN;

-- 1. DATA PENGGUNA
INSERT INTO pengguna
(id_pengguna, nama, email, password, no_telepon)
VALUES
(1, 'Andi Saputra', 'andi@gmail.com', 'password123', '081234567801'),
(2, 'Budi Santoso', 'budi@gmail.com', 'password123', '081234567802'),
(3, 'Citra Sari', 'citra@gmail.com', 'password123', '081234567803'),
(4, 'Dina Putri', 'dina@gmail.com', 'password123', '081234567804'),
(5, 'Eko Pratama', 'eko@gmail.com', 'password123', '081234567805');

-- 2. DATA ORGANISASI
INSERT INTO organisasi
(id_organisasi, nama_organisasi, deskripsi, email, no_telepon)
VALUES
(1, 'BEM Kampus', 'Organisasi mahasiswa tingkat kampus',
 'bem@kampus.ac.id', '081111111101'),
(2, 'Himpunan Informatika', 'Himpunan mahasiswa bidang informatika',
 'himatif@kampus.ac.id', '081111111102'),
(3, 'UKM Seni dan Budaya', 'Organisasi kegiatan seni dan budaya',
 'ukm.seni@kampus.ac.id', '081111111103');

-- 3. DATA KATEGORI ACARA
INSERT INTO kategori_acara
(id_kategori, nama_kategori)
VALUES
(1, 'Seminar'),
(2, 'Workshop'),
(3, 'Konser'),
(4, 'Perlombaan');

-- 4. DATA LOKASI
INSERT INTO lokasi
(id_lokasi, nama_lokasi, alamat, kota)
VALUES
(1, 'Auditorium Kampus', 'Jalan Pendidikan No. 1', 'Medan'),
(2, 'Aula Utama', 'Jalan Kampus No. 2', 'Medan'),
(3, 'Gedung Serbaguna', 'Jalan Merdeka No. 3', 'Medan'),
(4, 'Lapangan Kampus', 'Jalan Universitas No. 4', 'Medan');

-- 5. DATA ACARA
INSERT INTO acara
(id_acara, id_organisasi, id_kategori, id_lokasi,
 nama_acara, deskripsi, tanggal_acara,
 waktu_mulai, waktu_selesai, status_acara)
VALUES
(1, 1, 1, 1, 'Seminar Teknologi Digital',
 'Seminar mengenai perkembangan teknologi digital',
 '2027-01-15', '09:00', '12:00', 'aktif'),

(2, 2, 2, 2, 'Workshop Pemrograman Web',
 'Pelatihan dasar pengembangan website',
 '2027-01-20', '10:00', '15:00', 'aktif'),

(3, 3, 3, 4, 'Festival Musik Kampus',
 'Pertunjukan musik mahasiswa',
 '2027-02-05', '18:00', '22:00', 'aktif'),

(4, 1, 4, 3, 'Kompetisi Desain Poster',
 'Perlombaan desain poster kreatif',
 '2027-02-12', '09:00', '16:00', 'aktif'),

(5, 2, 1, 1, 'Seminar Artificial Intelligence',
 'Seminar pengenalan kecerdasan buatan',
 '2027-02-20', '09:00', '12:00', 'aktif');

-- 6. DATA TIKET
INSERT INTO tiket
(id_tiket, id_acara, nama_tiket, harga, kuota)
VALUES
(1, 1, 'Reguler', 50000, 100),
(2, 1, 'VIP', 100000, 30),
(3, 2, 'Reguler', 75000, 80),
(4, 2, 'Premium', 125000, 30),
(5, 3, 'Reguler', 50000, 200),
(6, 3, 'VIP', 100000, 50),
(7, 4, 'Peserta', 25000, 100),
(8, 5, 'Reguler', 60000, 100);

-- 7. DATA PEMESANAN
INSERT INTO pemesanan
(id_pemesanan, id_pengguna, id_tiket,
 tanggal_pemesanan, jumlah_tiket, total_harga, status_pemesanan)
VALUES
(1, 1, 1, '2026-12-01 09:00:00', 2, 100000, 'dibayar'),
(2, 2, 2, '2026-12-01 10:00:00', 1, 100000, 'dibayar'),
(3, 3, 3, '2026-12-02 08:30:00', 2, 150000, 'menunggu'),
(4, 4, 5, '2026-12-02 09:00:00', 3, 150000, 'dibayar'),
(5, 5, 4, '2026-12-02 10:00:00', 1, 125000, 'dibatalkan'),
(6, 1, 6, '2026-12-02 11:00:00', 2, 200000, 'dibayar'),
(7, 2, 7, '2026-12-02 12:00:00', 4, 100000, 'menunggu');

-- 8. DATA PEMBAYARAN
INSERT INTO pembayaran
(id_pembayaran, id_pemesanan, metode_pembayaran,
 tanggal_pembayaran, jumlah_pembayaran, status_pembayaran)
VALUES
(1, 1, 'Transfer Bank', '2026-12-01 09:15:00', 100000, 'berhasil'),
(2, 2, 'E-Wallet', '2026-12-01 10:15:00', 100000, 'berhasil'),
(3, 3, 'Transfer Bank', NULL, 150000, 'menunggu'),
(4, 4, 'E-Wallet', '2026-12-02 09:15:00', 150000, 'berhasil'),
(5, 5, 'Transfer Bank', NULL, 125000, 'gagal'),
(6, 6, 'Transfer Bank', '2026-12-02 11:15:00', 200000, 'berhasil'),
(7, 7, 'E-Wallet', NULL, 100000, 'menunggu');

-- Menyesuaikan sequence SERIAL setelah ID diisi manual
SELECT setval(
    pg_get_serial_sequence('pengguna', 'id_pengguna'),
    (SELECT MAX(id_pengguna) FROM pengguna)
);

SELECT setval(
    pg_get_serial_sequence('organisasi', 'id_organisasi'),
    (SELECT MAX(id_organisasi) FROM organisasi)
);

SELECT setval(
    pg_get_serial_sequence('kategori_acara', 'id_kategori'),
    (SELECT MAX(id_kategori) FROM kategori_acara)
);

SELECT setval(
    pg_get_serial_sequence('lokasi', 'id_lokasi'),
    (SELECT MAX(id_lokasi) FROM lokasi)
);

SELECT setval(
    pg_get_serial_sequence('acara', 'id_acara'),
    (SELECT MAX(id_acara) FROM acara)
);

SELECT setval(
    pg_get_serial_sequence('tiket', 'id_tiket'),
    (SELECT MAX(id_tiket) FROM tiket)
);

SELECT setval(
    pg_get_serial_sequence('pemesanan', 'id_pemesanan'),
    (SELECT MAX(id_pemesanan) FROM pemesanan)
);

SELECT setval(
    pg_get_serial_sequence('pembayaran', 'id_pembayaran'),
    (SELECT MAX(id_pembayaran) FROM pembayaran)
);

COMMIT;
