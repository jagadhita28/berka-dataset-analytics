## Laporan Kualitas Berka Dataset

Laporan ini merangkum temuan pada data Berka dan perlakuan yang digunakan saat pengolahan data.

## Temuan Data
|Temuan|Deskripsi|
|---|---|
|Tipe transaksi `VYBER`|Terdapat 16.666 baris yang tidak tercantum dalam dokumentasi. Uji selisih saldo menunjukkan bahwa `VYBER` selalu mengurangi saldo, sehingga diperlakukan sebagai debit|
|Kolom `payments`|Berisi nilai desimal. Gunakan `::numeric` untuk mengonversi nilainya|
|Distrik 69|Kolom `A12` dan `A15` bernilai `?`, yang menandakan data tidak tersedia|
|Hubungan antartabel|Tidak ditemukan pinjaman atau transaksi tanpa akun induk. Tidak ada akun dengan lebih dari satu pinjaman|

## Kelengkapan Data Transaksi
|Kolom|Persentase Kosong|
|---|---:|
|`operation`|17,34%|
|`k_symbol`|50,68%|
|`bank`|74,11%|
