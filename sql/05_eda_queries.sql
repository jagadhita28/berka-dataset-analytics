-- Komposisi portofolio menurut status
select status, count(*) as n_pinjaman,
	round(100.0 * count(*) / sum(count(*)) over (), 1) as pct_pinjaman,
	sum(amount) as nilai_czk,
	round(100.0 * sum(amount) / sum(sum(amount)) over(), 1) as pct_nilai
from berka.loan
group by status 
order by status;

-- Q1. Gagal bayar pada pinjaman selesai menurut durasi
select duration_months ,
	count(*) as n_pinjaman,
	count(*) filter (where is_finished) as n_selesai,
	count(*) filter (where is_default) as n_gagal,
	round(100.0 * count(*) filter (where is_default) / nullif(count(*) filter (where is_finished), 0), 2) as pct_gagal_bayar
from berka.loan
group by duration_months
order by duration_months;

-- Q2. Arus kas bulanan portofolio dengan rata-rata bergulir 3 bulan (window function)
with monthly as(
	select date_trunc('month', trans_date)::date as bulan,
		sum(amount) filter (where type = 'PRIJEM') as kredit,
		sum(amount) filter (where type <> 'PRIJEM') as debit
	from berka.trans
	group by 1
)
select bulan, round(kredit - debit) as arus_bersih,
	round(avg(kredit - debit) over (order by bulan rows between 2 preceding and current row)) as arus_bersih_gulir_3m
from monthly
order by bulan;


-- Q3. Gagal bayar per wilayah, hanya wilayah dengan minimal 20 pinjaman selesai, lengkap dengan peringkat
with reg as (
	select region, count(*) filter (where is_finished) as n_selesai,
		count(case when is_default then 1 end) as n_gagal
	from berka.loan_features
	group by region
)
select region, n_selesai, n_gagal,
	round(100.0 * n_gagal / n_selesai, 1) as pct_gagal_bayar,
	rank() over (order by n_gagal::numeric / n_selesai desc) as peringkat
from reg
where n_selesai >= 20
order by peringkat;

-- Q4. Profil pinjaman selesai sebelum pinjaman diberikan, berdasarkan status
select lf.status , count(*) as n, round(avg(lf.amount)) as avg_jumlah_pinjaman,
	round((percentile_cont(0.5) within group(order by lf.avg_balance_6m))::numeric) as median_avg_balance_6m,
	round((percentile_cont(0.5) within group(order by lf.min_balance_6m))::numeric) as median_min_balance_6m,
	round(avg(lf.n_trans_6m), 1) as avg_jumlah_transaksi_6m,
	count(case when (lf.loan_date - a.created_date) < 180 then 1 end) as account_below_180_days
from berka.loan_features lf 
join berka.account a using (account_id)
where lf.is_finished 
group by lf.status
order by lf.status;

-- Q5. Sebaran tahun pinjaman selesai, untuk menilai fitur distrik bertahun 1995 dan 1996
select extract(year from loan_date)::int as tahun_pinjaman,
	count(*) as n_selesai,
	count(*) filter (where is_default) as n_gagal
from berka.loan_features
where is_finished
group by 1
order by 1;

-- Q6. Ringkasan: pinjaman selesai yang diberikan sebelum tahun statistik distrik
select count(*) as n_selesai,
	count(*) filter (where loan_date < '1995-01-01') as sebelum_1995,
	count(*) filter (where loan_date < '1996-01-01') as sebelum_1996
from berka.loan_features
where is_finished;

