drop view if exists berka.trans_labeled;
drop table if exists berka.ref_code;

create table berka.ref_code (
	kolom text,		-- kolom asal kode
	kode text,		-- nilai pada data '(kosong)' untuk nilai kosong
	arti_en text,	-- arti menurut dokumentasi
	arti_id text,	-- penjelasan dalam Bhs Indonesia
	primary key (kolom, kode)		
);

insert into berka.ref_code (kolom, kode, arti_en, arti_id) values 
 ('type',     'PRIJEM',         'Credit',                              'Kredit, uang masuk ke rekening'),
 ('type',     'VYDAJ',          'Debit (withdrawal)',                  'Debit, uang keluar dari rekening'),
 ('type',     'VYBER',          '(tidak ada di dokumentasi)',          'Tidak terdokumentasi. Pada data selalu berpasangan dengan operasi VYBER dan menurunkan saldo, sehingga diperlakukan sebagai debit'),
 ('operation','VKLAD',          'Credit in cash',                      'Setoran tunai'),
 ('operation','PREVOD Z UCTU',  'Collection from another bank',        'Transfer masuk dari bank lain'),
 ('operation','VYBER',          'Withdrawal in cash',                  'Penarikan tunai'),
 ('operation','VYBER KARTOU',   'Credit card withdrawal',              'Penarikan tunai dengan kartu kredit'),
 ('operation','PREVOD NA UCET', 'Remittance to another bank',          'Transfer keluar ke bank lain'),
 ('operation','(kosong)',       '(tidak ada di dokumentasi)',          'Tidak tercatat. Pada data seluruhnya adalah bunga yang dikreditkan (k_symbol UROK)'),
 ('k_symbol', 'POJISTNE',       'Insurance payment',                   'Pembayaran asuransi'),
 ('k_symbol', 'SLUZBY',         'Payment of statement',                'Biaya layanan atau pembayaran laporan rekening'),
 ('k_symbol', 'UROK',           'Interest credited',                   'Bunga yang dikreditkan ke rekening'),
 ('k_symbol', 'SANKC. UROK',    'Sanction interest if negative balance','Bunga sanksi karena saldo negatif'),
 ('k_symbol', 'SIPO',           'Household payment',                   'Pembayaran rumah tangga'),
 ('k_symbol', 'DUCHOD',         'Old-age pension payment',             'Pembayaran pensiun hari tua'),
 ('k_symbol', 'UVER',           'Loan payment',                        'Pembayaran cicilan pinjaman'),
 ('k_symbol', '(kosong)',       '(tidak ada di dokumentasi)',          'Tanpa karakterisasi');

create view berka.trans_labeled as
select t.trans_id, t.account_id, t.trans_date, t.type, ty.arti_id as type_label,
	coalesce(nullif(t.operation, ''), '(kosong)') as operation, op.arti_id as operation_label,
	coalesce(nullif(t.k_symbol, ''), '(kosong)') as k_symbol, ks.arti_id as k_symbol_label, t.amount,
	case when t.type = 'PRIJEM' then t.amount else -t.amount end as signed_amount, t.balance
from berka.trans t
left join berka.ref_code ty on ty.kolom = 'type' and ty.kode = t.type
left join berka.ref_code op on op.kolom = 'operation' and op.kode = coalesce(nullif(t.operation, ''), '(kosong)')
left join berka.ref_code ks on ks.kolom = 'k_symbol' and ks.kode = coalesce(t.k_symbol, '(kosong)');
