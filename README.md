# Pemantauan Risiko Portofolio Pinjaman Ritel (Dataset Berka)

Analisis data rekening, transaksi, dan pinjaman sebuah bank di Ceko (PKDD'99) untuk membantu manajer bank menentukan pemohon dan pinjaman berjalan yang perlu perhatian lebih.

**Status:** eksplorasi data. Model pemeringkatan dan dashboard belum tersedia.

## Ringkasan Temuan Sementara

- Tingkat gagal bayar pinjaman selesai 13,2% (31 dari 234). Tingkat menunggak pinjaman berjalan 10,0% (45 dari 448).
- Peminjam yang gagal bayar cenderung memiliki pinjaman lebih besar, saldo lebih rendah, dan rekening lebih baru.
- Kelima pinjaman selesai dengan saldo negatif dalam 6 bulan sebelum pencairan berakhir gagal bayar. Cakupannya hanya 5 dari 31 kasus gagal bayar.
- Arus kas bersih seluruh rekening negatif setiap Januari dan Juni pada 1994 sampai 1998.
- Perbedaan gagal bayar antardurasi belum dapat disimpulkan.

## Pertanyaan Bisnis

| No | Pertanyaan | Status |
|---|---|---|
| 1 | Bagaimana komposisi portofolio menurut status, durasi, dan jumlah? | Terjawab |
| 2 | Wilayah atau durasi mana yang gagal bayarnya tinggi? | Belum konklusif |
| 3 | Bagaimana arus kas bulanan bergerak? | Terjawab untuk seluruh rekening |
| 4 | Perilaku rekening apa yang terkait dengan gagal bayar? | Eksplorasi awal |
| 5 | Berapa persen gagal bayar tertangkap pada peringkat teratas? | Belum dikerjakan |

## Data

Dataset Berka disusun oleh Petr Berka dan Marta Sochorova, terdiri atas 8 tabel: 4.500 rekening, 5.369 nasabah, 682 pinjaman, dan 1.056.320 transaksi. Data mentah tidak disertakan di repositori.

- [Deskripsi dataset (UNC Charlotte)](https://webpages.charlotte.edu/mirsad/itcs6265/group1/domain.html)
- [Deskripsi dataset (CTU Relational Repository)](https://relational.fel.cvut.cz/dataset/Financial)

![Diagram relasi tabel](docs/er_diagram_berka.png)

## Definisi Metrik

| Status | Arti |
|---|---|
| A | Selesai, lunas |
| B | Selesai, tidak lunas |
| C | Berjalan, lancar |
| D | Berjalan, menunggak |

- Gagal bayar = B / (A + B)
- Menunggak = D / (C + D)

Kedua istilah ini bukan padanan resmi NPL atau kolektabilitas OJK.

## Temuan

### 1. Komposisi Portofolio

Portofolio berisi 682 pinjaman senilai 103,3 juta CZK, dicairkan Juli 1993 sampai Desember 1998. Jumlah pinjaman per durasi (12 sampai 60 bulan) relatif merata, yaitu 130 sampai 145.

| Status | Jumlah | Porsi jumlah | Porsi nilai |
|---|---:|---:|---:|
| A | 203 | 29,8% | 18,0% |
| B | 31 | 4,5% | 4,2% |
| C | 403 | 59,1% | 66,9% |
| D | 45 | 6,6% | 10,9% |

### 2. Gagal Bayar menurut Durasi dan Wilayah

![Gagal bayar menurut durasi](docs/gagal-bayar-pinjaman-menurut-durasi.png)

| Durasi (bulan) | Pinjaman selesai | Gagal | Tingkat | Interval Wilson 95% |
|---:|---:|---:|---:|---|
| 12 | 103 | 10 | 9,7% | 5,4% sampai 17,0% |
| 24 | 75 | 11 | 14,7% | 8,4% sampai 24,4% |
| 36 | 39 | 7 | 17,9% | 9,0% sampai 32,7% |
| 48 | 13 | 2 | 15,4% | 4,3% sampai 42,2% |
| 60 | 4 | 1 | 25,0% | 4,6% sampai 69,9% |

Interval saling tumpang tindih dan uji tren linear tidak signifikan (p sekitar 0,15). Durasi juga tercampur dengan tahun pencairan, karena pinjaman panjang hanya bisa selesai bila dicairkan di awal periode data.

Di antara wilayah dengan minimal 20 pinjaman selesai, tingkat tertinggi ada di Bohemia Barat (22,7%) dan Bohemia Selatan (21,7%). Masing-masing hanya memiliki 5 kasus, sehingga peringkat ini belum dapat diandalkan.

### 3. Arus Kas Bulanan

Arus bersih tahunan seluruh rekening selalu positif. Defisit Januari membesar dari 5,4 juta CZK (1994) menjadi 33,5 juta CZK (1998) dan diikuti pemulihan pada Februari. Penyebabnya belum diselidiki.

### 4. Perilaku Rekening Sebelum Pinjaman

| Ukuran (6 bulan sebelum pencairan) | Lunas (n=203) | Gagal bayar (n=31) |
|---|---:|---:|
| Rata-rata nilai pinjaman (CZK) | 91.641 | 140.721 |
| Median saldo rata-rata (CZK) | 43.956 | 34.798 |
| Median saldo minimum (CZK) | 17.936 | 1.000 |
| Rata-rata jumlah transaksi | 40,6 | 32,8 |
| Rekening berumur di bawah 180 hari | 28 | 11 |

Hubungan ini bersifat deskriptif, bukan sebab akibat. Selisih jumlah transaksi dapat dipengaruhi umur rekening yang belum mencapai 6 bulan.

### 5. Pencegahan Kebocoran Data

Bila seluruh riwayat transaksi dipakai, 31 dari 31 pinjaman gagal bayar pernah bersaldo negatif, sedangkan pinjaman lunas tidak satu pun. Bila hanya data sebelum pencairan yang dipakai, angkanya turun menjadi 5 dari 31. Karena itu, fitur transaksi dibatasi pada periode sebelum pinjaman diberikan.

## Keterbatasan

- Data berasal dari satu bank di Ceko pada 1993 sampai 1998 dan tidak mewakili kondisi perbankan Indonesia saat ini.
- Kasus gagal bayar hanya 31.
- Statistik distrik bertahun 1995 dan 1996. Sebanyak 105 dari 234 pinjaman selesai dicairkan sebelum 1995, sehingga fitur distrik berisiko membocorkan informasi masa depan.
- Saldo rata-rata dihitung per transaksi, bukan per hari.

## Struktur Repositori

| Folder | Isi |
|---|---|
| `docs/` | Konteks bisnis, definisi metrik, kualitas data, ERD |
| `sql/` | Pipeline PostgreSQL dan query eksplorasi |
| `notebooks/` | Analisis Python |
| `dashboard/`, `scripts/` | Belum terisi |

## Cara Menjalankan

1. Siapkan 8 berkas data Berka dan sebuah database PostgreSQL.
2. Jalankan `sql/01_staging_ddl.sql`.
3. Impor data ke tabel `berka.stg_*` dengan DBeaver (berkas `order` masuk ke `stg_permanent_order`).
4. Jalankan `01b`, `02`, `03`, `03b`, `04`, `04b`, lalu `05` secara berurutan.
5. Jalankan notebook melalui PowerShell:

```powershell
python -m venv .venv
.venv\Scripts\Activate.ps1
pip install -r requirements.txt notebook
$env:BERKA_DB_URL = "postgresql+psycopg://USER:PASSWORD@localhost:5432/NAMA_DATABASE"
jupyter notebook notebooks/eda_default_by_duration.ipynb
```

## Langkah Lanjutan

1. Membandingkan gagal bayar antardurasi dengan mengontrol tahun pencairan.
2. Membangun baseline pemeringkatan (regresi logistik) dengan evaluasi PR-AUC, KS, Gini, dan recall pada kelompok teratas.
3. Membuat dashboard pemantauan.