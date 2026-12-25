## Status Pinjaman
Status pinjaman mengacu pada variabel `status` dalam tabel `loan`dataset Berka, sumber dataset tercantum di `docs/brief.md`

| Status | Deskripsi |
|---|---|
|**A**|stands for contract finished, no problems|
|**B**|stands for contract finished, loan not payed|
|**C**|stands for running contract, OK this-far|
|**D**|stands for running contract, client in debt|

## Metrik
1. **Gagal Bayar** = status B dibagi (A + B), dihitung pada 234 pinjaman selesai.
2. **Menunggak** = status D dibagi (C + D), dihitung pada 448 pinjaman berjalan.