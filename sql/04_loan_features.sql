-- Fitur pinjaman. Hanya transaksi sebelum tanggal pinjaman (6 bulan terakhir) yang dipakai

drop table if exists berka.loan_features ;

create table berka.loan_features as
with pre as (
	select l.loan_id, 
		count(t.trans_id) as n_trans_6m,
		coalesce(sum(t.amount) filter (where t.type = 'PRIJEM'), 0) as credit_6m,
		coalesce(sum(t.amount) filter (where t.type <> 'PRIJEM'), 0) as debit_6m, -- VYDAJ dan VYBER sama-sama debit
		avg(t.balance) as avg_balance_6m,
		min(t.balance) as min_balance_6m,
		count(*) filter (where t.balance < 0) as n_negative_balance_6m
	from berka.loan l
	left join berka.trans t
		on t.account_id = l.account_id
		and t.trans_date < l.loan_date	-- batasan temporal
		and t.trans_date >= (l.loan_date - interval '6 months')::date
	group by l.loan_id
)
select l.loan_id ,l.account_id ,l.loan_date ,l.amount ,l.duration_months ,l.payments , l.status ,
	l.is_finished ,l.is_running ,l.is_default ,l.is_arrears ,a.frequency ,d.region ,d.avg_salary ,
	d.unemp_rate_95 ,d.unemp_rate_96 ,p.n_trans_6m,p.credit_6m ,p.debit_6m ,p.avg_balance_6m ,
	p.min_balance_6m ,p.n_negative_balance_6m
from berka.loan l 
join berka.account a using (account_id)
join berka.district d  on d.district_id  = a.district_id 
join pre p using (loan_id);

alter table berka.loan_features add primary key (loan_id);