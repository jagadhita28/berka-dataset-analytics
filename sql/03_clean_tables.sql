drop table if exists berka.trans, berka.loan, berka.disp, berka.client,
berka.account, berka.district cascade;

create table berka.district as
select a1::int as district_id, a2 as district_name, a3 as region, a4::int as inhabitants, a10::numeric as urban_ratio,
	a11::int as avg_salary, nullif(a12, '?')::numeric as unemp_rate_95, a13::numeric as unemp_rate_96,
	a14::int as entrepreneurs_per_1000, nullif(a15, '?')::int as crimes_95, a16::int as crimes_96
from berka.stg_district;
alter table berka.district add primary key (district_id);

create table berka.account as
select account_id::int as account_id, district_id::int as district_id, frequency,
	to_date('19' || lpad(date, 6, '0'), 'YYYYMMDD') as created_date               -- Asumsi: seluruh tahun 19XX
from berka.stg_account;
alter table berka.account add primary key (account_id);
alter table berka.account add foreign key (district_id) references berka.district(district_id);

create table berka.client as
with b as (select client_id::int as client_id, district_id::int as district_id,
		lpad(birth_number, 6, '0') as birthnum from berka.stg_client)
select client_id, district_id,
	case when substr(birthnum, 3, 2)::int > 12 then 'Female' else 'Male' end as gender, -- bulan +50 untuk perempuan
	make_date(1900 + substr(birthnum, 1, 2)::int,
	case when substr(birthnum, 3, 2)::int > 12
	then substr(birthnum, 3, 2)::int - 50
	else substr(birthnum, 3, 2)::int end,
	substr(birthnum, 5, 2):: int) as birth_date
from b;
alter table berka.client add primary key (client_id);
alter table berka.client add foreign key (district_id) references berka.district (district_id);

create table berka.disp as
select disp_id::int as disp_id, client_id::int as client_id, account_id::int as account_id, type as disp_type
from berka.stg_disp;
alter table berka.disp add primary key (disp_id);
alter table berka.disp add foreign key (client_id) references berka.client (client_id);
alter table berka.disp add foreign key (account_id) references berka.account (account_id);

create table berka.loan as
with l as (
	select loan_id::int as loan_id, account_id::int as account_id,
		to_date('19' || lpad(date, 6, '0'), 'YYYYMMDD') as loan_date, amount::int as amount,
		duration::int as duration_months, payments::numeric as payments, status
	from berka.stg_loan
)
select *,
	(loan_date + make_interval(months => duration_months))::date as planned_end_date,
	status in ('A', 'B') as is_finished,
	status in ('C', 'D') as is_running,
	status = 'B' as is_default,            -- selesai namun tidak lunas
	status = 'D' as is_arrears             -- berjalan dan menunggak
from l;
alter table berka.loan add primary key (loan_id);
alter table berka.loan add constraint uq_loan_account unique (account_id);
alter table berka.loan add foreign key (account_id) references berka.account (account_id);

create table berka.trans as
select trans_id::int as trans_id, account_id::int as account_id, to_date('19' || lpad(date, 6, '0'), 'YYYYMMDD') as trans_date,
	type, operation, amount::numeric as amount, balance::numeric as balance,
	nullif(trim(k_symbol), '') as k_symbol
from berka.stg_trans;
alter table berka.trans add primary key (trans_id);
alter table berka.trans add foreign key (account_id) references berka.account (account_id);
create index idx_trans_account_date on berka.trans (account_id, trans_date);
	

