-- Tabel staging bertipe text. Dibuat lebih dulu agar Import Data memetakan ke tabel yang sudah ada

create schema if not exists berka;

drop table if exists berka.stg_account, berka.stg_card, berka.stg_client, berka.stg_disp, berka.stg_district, berka.stg_loan,
berka.stg_permanent_order, berka.stg_trans;

create table berka.stg_account (account_id text, district_id text, frequency text, date text);

create table berka.stg_card (card_id text, disp_id text, type text, issued text);

create table berka.stg_client (client_id text, birth_number text, district_id text);

create table berka.stg_disp (disp_id text, client_id text, account_id text, type text);

create table berka.stg_district (a1 text, a2 text, a3 text, a4 text, a5 text, a6 text, a7 text, a8 text,
a9 text, a10 text, a11 text, a12 text, a13 text, a14 text, a15 text, a16 text);

create table berka.stg_loan (loan_id text, account_id text, date text, amount text, duration text, payments text, status text);

create table berka.stg_permanent_order (order_id text, account_id text, bank_to text, account_to text, amount text, k_symbol text);

create table berka.stg_trans (trans_id text, account_id text, date text, type text, operation text, amount text, balance text, k_symbol text, bank text, account text);