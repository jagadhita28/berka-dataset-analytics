-- Demonstrasi kebocoran temporal pinjaman yang sudah selesai (A dan B)

with alltime as (
	select l.loan_id, min(t.balance) as min_bal_all
	from berka.loan l join berka.trans t using (account_id)
	group by l.loan_id 
)
select lf.status,
	count(*) as n,
	count(*) filter (where a.min_bal_all < 0) as min_saldo_alltime_negative,
	count(*) filter (where lf.min_balance_6m < 0) as min_saldo_6m_before_loan_negative
from berka.loan_features lf
join alltime a using (loan_id)
where lf.is_finished
group by lf.status
order by lf.status;
