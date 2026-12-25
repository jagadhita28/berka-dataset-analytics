-- Validasi jumlah baris staging terhadap jumlah baris berkas CSV pada Data Source Berka

select t as tabel, n as jumlah_baris, expected as diharapkan, n = expected as cocok
from (
select 'account' as t, count(*) as n, 4500 as expected from berka.stg_account sa 
union all select 'card', count(*), 892 from berka.stg_card sc 
union all select 'client', count(*), 5369 from berka.stg_client sc 
union all select 'disp', count(*), 5369 from berka.stg_disp sd 
union all select 'district', count(*), 77 from berka.stg_district sd 
union all select 'loan', count(*), 682 from berka.stg_loan sl 
union all select 'permanent_order',count(*), 6471 from berka.stg_permanent_order spo 
union all select 'trans', count(*), 1056320 from berka.stg_trans st 
) x
order by t;