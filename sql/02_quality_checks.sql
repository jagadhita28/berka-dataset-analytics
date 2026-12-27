-- 1. Nilai yang tidak terdokumentasi pada kolom kode (harus dikonfirmasi sebelum dipakai)
select 'trans.type' as kolom, type as nilai, count(*) as n from berka.stg_trans st group by st."type" 
union all select 'trans.operation', operation, count(*) from berka.stg_trans st group by st.operation 
union all select 'loan.status', status, count(*) from berka.stg_loan sl  group by sl.status 
order by 1, 2;

-- 2. Integritas relasi: pinjaman atau transaksi tanpa akun induk, dan akun dengan lebih dari satu pinjaman
select
(select count(*) from berka.stg_loan sl left join berka.stg_account sa using (account_id) where sa.account_id is null) as pinjaman_tanpa_akun,
(select count(*) from berka.stg_trans st left join berka.stg_account sa  using (account_id) where sa.account_id is null) as transaksi_tanpa_akun,
(select count(*) from (select account_id from berka.stg_loan sl group by account_id having count(*) > 1) x) as akun_dengan_lebih_dari_1_pinjaman;


-- 3. Nilai non-numerik pada kolom demografi distrik
select a1 as district_id, a12, a15
from berka.stg_district sd 
where a12 !~ '^[0-9.]+$' or a15 !~ '^[0-9.]+$';

-- 4. Proporsi nilai kosong pada kolom transaksi (persentase)
select
	round(100.0 * count(*) filter (where nullif(trim(operation), '') is null) / count(*), 2) as pct_operation_kosong,
	round(100.0 * count(*) filter (where nullif(trim(k_symbol), '') is null) / count(*), 2) as pct_k_symbol_kosong,
	round(100.0 * count(*) filter (where nullif(trim(bank), '') is null) / count(*), 2) as pct_bank_kosong
from berka.stg_trans;
