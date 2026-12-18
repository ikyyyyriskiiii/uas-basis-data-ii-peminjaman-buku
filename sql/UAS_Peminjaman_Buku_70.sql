-- =====================================================================
-- UAS BASIS DATA II - SISTEM INFORMASI PEMINJAMAN BUKU "CAHAYA ILMU"
-- Database & tabel diimbuhi 2 digit terakhir NIM: 70
-- Anggota: I Dewa Gede Krisna Putra (H253600470)
-- Jalankan: mysql -u root < UAS_Peminjaman_Buku_70.sql
-- =====================================================================

SET NAMES utf8mb4;
DROP DATABASE IF EXISTS db_perpustakaan70;
CREATE DATABASE db_perpustakaan70
  CHARACTER SET utf8mb4 COLLATE utf8mb4_unicode_ci;
USE db_perpustakaan70;

-- ---------------------------------------------------------------------
-- 1. TABEL INDUK
-- ---------------------------------------------------------------------
CREATE TABLE anggota70 (
  id_anggota   CHAR(6)      NOT NULL,
  nama         VARCHAR(60)  NOT NULL,
  alamat       VARCHAR(120) NOT NULL,
  no_telepon   VARCHAR(15)  NOT NULL,
  tgl_daftar   DATE         NOT NULL,
  PRIMARY KEY (id_anggota)
) ENGINE=InnoDB;

CREATE TABLE kategori70 (
  id_kategori   CHAR(5)     NOT NULL,
  nama_kategori VARCHAR(30) NOT NULL,
  PRIMARY KEY (id_kategori),
  UNIQUE KEY uq_kategori_nama (nama_kategori)
) ENGINE=InnoDB;

CREATE TABLE penerbit70 (
  id_penerbit   CHAR(5)     NOT NULL,
  nama_penerbit VARCHAR(60) NOT NULL,
  kota          VARCHAR(40) NOT NULL,
  PRIMARY KEY (id_penerbit)
) ENGINE=InnoDB;

CREATE TABLE pengarang70 (
  id_pengarang  CHAR(5)     NOT NULL,
  nama_pengarang VARCHAR(60) NOT NULL,
  asal_negara   VARCHAR(40) NOT NULL,
  PRIMARY KEY (id_pengarang)
) ENGINE=InnoDB;

CREATE TABLE petugas70 (
  id_petugas  CHAR(5)     NOT NULL,
  nama_petugas VARCHAR(60) NOT NULL,
  username    VARCHAR(30) NOT NULL,
  PRIMARY KEY (id_petugas),
  UNIQUE KEY uq_petugas_username (username)
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 2. TABEL BUKU (FK ke kategori & penerbit)
-- ---------------------------------------------------------------------
CREATE TABLE buku70 (
  kode_buku    CHAR(5)      NOT NULL,
  judul        VARCHAR(120) NOT NULL,
  tahun_terbit YEAR         NOT NULL,
  stok         INT          NOT NULL,
  id_kategori  CHAR(5)      NOT NULL,
  id_penerbit  CHAR(5)      NOT NULL,
  PRIMARY KEY (kode_buku),
  CONSTRAINT fk_buku_kategori70 FOREIGN KEY (id_kategori)
    REFERENCES kategori70 (id_kategori) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_buku_penerbit70 FOREIGN KEY (id_penerbit)
    REFERENCES penerbit70 (id_penerbit) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 3. TABEL RELASI M:N BUKU - PENGARANG
-- ---------------------------------------------------------------------
CREATE TABLE buku_pengarang70 (
  kode_buku    CHAR(5) NOT NULL,
  id_pengarang CHAR(5) NOT NULL,
  PRIMARY KEY (kode_buku, id_pengarang),
  CONSTRAINT fk_bp_buku70 FOREIGN KEY (kode_buku)
    REFERENCES buku70 (kode_buku) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_bp_pengarang70 FOREIGN KEY (id_pengarang)
    REFERENCES pengarang70 (id_pengarang) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 4. TABEL PEMINJAMAN (FK ke anggota & petugas)
-- ---------------------------------------------------------------------
CREATE TABLE peminjaman70 (
  no_peminjaman    CHAR(7) NOT NULL,
  tgl_pinjam       DATE    NOT NULL,
  tgl_batas_kembali DATE   NOT NULL,
  id_anggota       CHAR(6) NOT NULL,
  id_petugas       CHAR(5) NOT NULL,
  PRIMARY KEY (no_peminjaman),
  CONSTRAINT fk_pjm_anggota70 FOREIGN KEY (id_anggota)
    REFERENCES anggota70 (id_anggota) ON UPDATE CASCADE ON DELETE RESTRICT,
  CONSTRAINT fk_pjm_petugas70 FOREIGN KEY (id_petugas)
    REFERENCES petugas70 (id_petugas) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 5. TABEL DETAIL_PEMINJAMAN (relasi M:N Peminjaman - Buku + atribut)
--    lama_terlambat & total_denda adalah atribut TURUNAN (dihitung saat query)
-- ---------------------------------------------------------------------
CREATE TABLE detail_peminjaman70 (
  no_peminjaman  CHAR(7)       NOT NULL,
  kode_buku      CHAR(5)       NOT NULL,
  jumlah         INT           NOT NULL DEFAULT 1,
  tgl_kembali    DATE          NULL,
  denda_per_hari DECIMAL(10,2) NOT NULL DEFAULT 1000.00,
  PRIMARY KEY (no_peminjaman, kode_buku),
  CONSTRAINT fk_dp_peminjaman70 FOREIGN KEY (no_peminjaman)
    REFERENCES peminjaman70 (no_peminjaman) ON UPDATE CASCADE ON DELETE CASCADE,
  CONSTRAINT fk_dp_buku70 FOREIGN KEY (kode_buku)
    REFERENCES buku70 (kode_buku) ON UPDATE CASCADE ON DELETE RESTRICT
) ENGINE=InnoDB;

-- ---------------------------------------------------------------------
-- 6. PENGISIAN DATA
-- ---------------------------------------------------------------------
INSERT INTO anggota70 (id_anggota, nama, alamat, no_telepon, tgl_daftar) VALUES
  ('AGT001', 'Budi Santoso', 'Jl. Merdeka No. 1, Samarinda', '081234567801', '2024-01-10'),
  ('AGT002', 'Siti Aminah', 'Jl. Sudirman No. 2, Samarinda', '081234567802', '2024-02-14'),
  ('AGT003', 'Andi Wijaya', 'Jl. Ahmad Yani No. 3, Samarinda', '081234567803', '2024-03-05'),
  ('AGT004', 'Dewi Lestari', 'Jl. Diponegoro No. 4, Samarinda', '081234567804', '2024-04-20'),
  ('AGT005', 'Rudi Hartono', 'Jl. Gajah Mada No. 5, Samarinda', '081234567805', '2024-05-11');

INSERT INTO kategori70 (id_kategori, nama_kategori) VALUES
  ('KTG01', 'Fiksi'),
  ('KTG02', 'Sains'),
  ('KTG03', 'Sejarah'),
  ('KTG04', 'Teknologi'),
  ('KTG05', 'Sastra');

INSERT INTO penerbit70 (id_penerbit, nama_penerbit, kota) VALUES
  ('PNB01', 'Gramedia Pustaka Utama', 'Jakarta'),
  ('PNB02', 'Erlangga', 'Jakarta'),
  ('PNB03', 'Mizan', 'Bandung'),
  ('PNB04', 'Andi Publisher', 'Yogyakarta'),
  ('PNB05', 'Balai Pustaka', 'Jakarta');

INSERT INTO pengarang70 (id_pengarang, nama_pengarang, asal_negara) VALUES
  ('PGR01', 'Andrea Hirata', 'Indonesia'),
  ('PGR02', 'Yuval Noah Harari', 'Israel'),
  ('PGR03', 'Pramoedya Ananta Toer', 'Indonesia'),
  ('PGR04', 'James Clear', 'Amerika Serikat'),
  ('PGR05', 'Tere Liye', 'Indonesia'),
  ('PGR06', 'Budi Raharjo', 'Indonesia'),
  ('PGR07', 'Abdul Kadir', 'Indonesia');

INSERT INTO petugas70 (id_petugas, nama_petugas, username) VALUES
  ('PTG01', 'Rina Kartika', 'rina'),
  ('PTG02', 'Adi Saputra', 'adi'),
  ('PTG03', 'Maya Sari', 'maya'),
  ('PTG04', 'Fajar Nugroho', 'fajar'),
  ('PTG05', 'Lina Marlina', 'lina');

INSERT INTO buku70 (kode_buku, judul, tahun_terbit, stok, id_kategori, id_penerbit) VALUES
  ('BK001', 'Laskar Pelangi', 2005, 5, 'KTG01', 'PNB01'),
  ('BK002', 'Sapiens: Riwayat Singkat Umat Manusia', 2011, 4, 'KTG02', 'PNB03'),
  ('BK003', 'Bumi Manusia', 1980, 3, 'KTG01', 'PNB05'),
  ('BK004', 'Atomic Habits', 2018, 6, 'KTG04', 'PNB01'),
  ('BK005', 'Hujan', 2016, 4, 'KTG01', 'PNB03'),
  ('BK006', 'Dasar-Dasar Pemrograman Python', 2020, 5, 'KTG04', 'PNB04'),
  ('BK007', 'Cerita Rakyat Nusantara', 2012, 3, 'KTG05', 'PNB02');

INSERT INTO buku_pengarang70 (kode_buku, id_pengarang) VALUES
  ('BK001', 'PGR01'),
  ('BK002', 'PGR02'),
  ('BK003', 'PGR03'),
  ('BK004', 'PGR04'),
  ('BK005', 'PGR05'),
  ('BK006', 'PGR06'),
  ('BK006', 'PGR07'),
  ('BK007', 'PGR05');

INSERT INTO peminjaman70 (no_peminjaman, tgl_pinjam, tgl_batas_kembali, id_anggota, id_petugas) VALUES
  ('PJM0001', '2026-11-01', '2026-11-08', 'AGT001', 'PTG01'),
  ('PJM0002', '2026-11-03', '2026-11-10', 'AGT002', 'PTG02'),
  ('PJM0003', '2026-11-05', '2026-11-12', 'AGT003', 'PTG03'),
  ('PJM0004', '2026-11-10', '2026-11-17', 'AGT004', 'PTG04'),
  ('PJM0005', '2026-11-12', '2026-11-19', 'AGT005', 'PTG05');

INSERT INTO detail_peminjaman70 (no_peminjaman, kode_buku, jumlah, tgl_kembali, denda_per_hari) VALUES
  ('PJM0001', 'BK001', 1, '2026-11-06', 1000.0),
  ('PJM0001', 'BK004', 1, '2026-11-07', 1000.0),
  ('PJM0002', 'BK002', 1, '2026-11-15', 1000.0),
  ('PJM0002', 'BK005', 1, '2026-11-09', 1000.0),
  ('PJM0003', 'BK003', 1, '2026-11-18', 1000.0),
  ('PJM0003', 'BK006', 1, '2026-11-10', 1000.0),
  ('PJM0004', 'BK007', 2, '2026-11-16', 1000.0),
  ('PJM0005', 'BK001', 1, '2026-11-20', 1000.0),
  ('PJM0005', 'BK004', 1, NULL, 1000.0);
