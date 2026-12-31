# Laporan Hasil Exploratory Data Analysis

Laporan ini merangkum hasil eksplorasi Dataset Berka untuk pemantauan risiko portofolio pinjaman ritel. Analisis mencakup komposisi pinjaman, gagal bayar, perilaku rekening sebelum pencairan, arus kas, dan ketersediaan fitur saat prediksi.

## Konteks dan Definisi

Data berasal dari satu bank di Ceko pada 1993–1998. Gagal bayar didefinisikan sebagai status `B` dibagi jumlah status `A` dan `B`. Menunggak didefinisikan sebagai status `D` dibagi jumlah status `C` dan `D`. Istilah ini mengikuti definisi proyek dan bukan padanan resmi NPL atau kolektabilitas OJK.

| Status | Arti | Jumlah pinjaman |
| --- | --- | ---: |
| `A` | Selesai, lunas | 203 |
| `B` | Selesai, tidak lunas | 31 |
| `C` | Berjalan, lancar | 403 |
| `D` | Berjalan, menunggak | 45 |
| **Total** | | **682** |

Nilai portofolio sekitar 103,3 juta CZK. Tingkat gagal bayar pinjaman selesai adalah 31 dari 234 (13,2%), dengan interval Wilson 95% sebesar 9,5%–18,2%. Tingkat menunggak pinjaman berjalan adalah 45 dari 448 (10,0%).

## Gagal Bayar Menurut Durasi

| Durasi | Pinjaman selesai | Gagal bayar | Tingkat gagal bayar | Interval Wilson 95% |
| --- | ---: | ---: | ---: | --- |
| 12 bulan | 103 | 10 | 9,7% | 5,4%–17,0% |
| 24 bulan | 75 | 11 | 14,7% | 8,4%–24,4% |
| 36 bulan | 39 | 7 | 17,9% | 9,0%–32,7% |
| 48 bulan | 13 | 2 | 15,4% | 4,3%–42,2% |
| 60 bulan | 4 | 1 | 25,0% | 4,6%–69,9% |
| **Total** | **234** | **31** | **13,2%** | **9,5%–18,2%** |

Sebagian besar pinjaman berdurasi panjang masih berjalan. Pinjaman panjang yang sudah selesai cenderung dicairkan lebih awal, sehingga perbandingan antardurasi tercampur dengan tahun pencairan dan rentan bias seleksi. Interval saling tumpang tindih dan uji tren linear yang dilaporkan tidak signifikan (p sekitar 0,15). Hasil ini belum mendukung kesimpulan bahwa durasi panjang lebih berisiko.

## Gagal Bayar Menurut Wilayah

Tujuh wilayah memenuhi ambang minimal 20 pinjaman selesai. Tingkat gagal bayar berkisar dari 5,0% di Bohemia Utara hingga 22,7% di Bohemia Barat.

| Wilayah (`region`) | Pinjaman selesai | Gagal bayar | Tingkat gagal bayar |
| --- | ---: | ---: | ---: |
| North Bohemia | 20 | 1 | 5,0% |
| West Bohemia | 22 | 5 | 22,7% |

Bohemia Selatan juga tercatat sebesar 21,7%. Selisih antarwilayah bersandar pada satu sampai enam kasus gagal bayar per wilayah, sehingga peringkatnya bersifat indikatif.

## Profil Sebelum Pinjaman

| Indikator | Status A, lunas (n=203) | Status B, gagal bayar (n=31) |
| --- | ---: | ---: |
| Rata-rata nilai pinjaman (CZK) | 91.641 | 140.721 |
| Median saldo rata-rata 6 bulan (CZK) | 43.956 | 34.798 |
| Median saldo minimum 6 bulan (CZK) | 17.936 | 1.000 |
| Rata-rata jumlah transaksi 6 bulan | 40,6 | 32,8 |
| Rekening berumur di bawah 180 hari | 28 dari 203 (13,8%) | 11 dari 31 (35,5%) |

Peminjam berstatus B cenderung memiliki pinjaman lebih besar, saldo lebih rendah, dan rekening lebih baru. Hubungan ini bersifat deskriptif. Jumlah transaksi dapat dipengaruhi oleh umur rekening yang belum mencapai enam bulan. Saldo rata-rata dihitung per transaksi, bukan per hari.

## Arus Kas Bulanan

Pada seluruh rekening, arus bersih tahunan selalu positif. Arus bersih bulanan negatif pada setiap Januari dan Juni selama 1994–1998. Defisit Januari meningkat dari 5,4 juta CZK pada 1994 menjadi 33,5 juta CZK pada 1998 dan diikuti pemulihan pada Februari. Penyebab pola ini belum diselidiki.

## Pencegahan Kebocoran Data

Jika seluruh riwayat transaksi digunakan, 31 dari 31 pinjaman berstatus B pernah memiliki saldo negatif, sedangkan tidak satu pun pinjaman berstatus A demikian. Ketika transaksi dibatasi pada enam bulan sebelum pencairan, hanya 5 dari 31 pinjaman berstatus B yang memiliki saldo negatif. Cakupannya terbatas pada lima kasus gagal bayar.

`sql/04_loan_features.sql` membatasi transaksi pada tanggal sebelum `loan_date` dan paling awal enam bulan sebelumnya. Pemeriksaan perbandingan dengan seluruh riwayat tersedia di `sql/04b_leakage_check.sql`.

### Ketersediaan Statistik Distrik

Tabel `berka.loan_features` memuat `avg_salary`, `unemp_rate_95`, dan `unemp_rate_96`. Tanggal pengukuran statistik perlu diperhatikan sebelum fitur digunakan untuk prediksi saat pencairan.

| Kolom | Penilaian ketersediaan |
| --- | --- |
| `unemp_rate_96` | Untuk pinjaman sebelum 1996, statistik 1996 belum tersedia. Sebanyak 156 dari 234 pinjaman selesai (sekitar dua pertiga) dicairkan sebelum 1996. |
| `unemp_rate_95` | Sebanyak 105 dari 234 pinjaman (sekitar 45%) dicairkan sebelum 1995. Untuk 51 pinjaman yang dicairkan pada 1995, ketersediaan bergantung pada waktu pengukuran statistik yang belum disebutkan dalam dokumentasi yang ditinjau. |
| `avg_salary` | Kolom tidak berlabel tahun, sehingga ketersediaannya saat pencairan tidak dapat dinilai dari nama kolom. |

Jika model hanya memakai `unemp_rate_95` dari kedua kolom pengangguran tersebut, 105 pinjaman pasti mendahului statistiknya dan 51 lainnya berpotensi demikian. Angka 156 dari 234 berlaku untuk penggunaan kolom 1996. Repositori saat ini memuat eksplorasi dan pembuatan fitur, sementara model pemeringkatan masih menjadi langkah lanjutan.

## Keterbatasan dan Langkah Lanjutan

- Data historis dari satu bank di Ceko tidak mewakili kondisi perbankan Indonesia saat ini.
- Hanya ada 31 kasus gagal bayar pada pinjaman selesai. Peringkat wilayah dan perbandingan durasi perlu ditafsirkan dengan hati-hati.
- Perbandingan durasi selanjutnya perlu mengendalikan tahun pencairan.
- Sebelum membangun model, pastikan tanggal ketersediaan statistik distrik dan gunakan fitur yang tersedia saat pencairan.
- Model pemeringkatan dan evaluasi PR-AUC, KS, Gini, serta recall pada kelompok teratas masih menjadi rencana pengembangan.

## Rujukan Repositori

- [README dan ringkasan temuan](https://github.com/jagadhita28/berka-dataset-analytics/blob/main/README.md)
- [Definisi metrik](https://github.com/jagadhita28/berka-dataset-analytics/blob/main/docs/metric_definition.md)
- [Query eksplorasi](https://github.com/jagadhita28/berka-dataset-analytics/blob/main/sql/05_eda_queries.sql)
- [Pembuatan fitur](https://github.com/jagadhita28/berka-dataset-analytics/blob/main/sql/04_loan_features.sql) dan [pemeriksaan kebocoran](https://github.com/jagadhita28/berka-dataset-analytics/blob/main/sql/04b_leakage_check.sql)
- [Notebook EDA durasi](https://github.com/jagadhita28/berka-dataset-analytics/blob/main/notebooks/eda_default_by_duration.ipynb)
