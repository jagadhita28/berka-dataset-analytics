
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

