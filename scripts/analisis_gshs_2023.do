* ==============================================================================
* Judul   : Hubungan Orang Tua-Remaja dengan Akumulasi Faktor Risiko Perilaku
*           Penyakit Tidak Menular pada Remaja Sekolah di Indonesia (GSHS 2023)
* Penulis : Ursula Sekarputri Nathania (Departemen Epidemiologi, FKM UI)
* Software: Stata 15
* ==============================================================================

version 15
clear all
set more off

* ------------------------------------------------------------------------------
* 1. MEMUAT DATA & PEMERIKSAAN AWAL (DATA EDITING)
* ------------------------------------------------------------------------------
* Catatan: Letakkan dataset asli GSHS Indonesia 2023 di dalam folder data/
use "data/GSHS_Indonesia_2023.dta", clear

* Pemeriksaan distribusi awal variabel mentah
codebook Q1_DE_AGE
codebook Q2_DE_SEX
codebook Q6_DB_FRUIT
codebook Q7_DB_VEG
codebook Q9_DB_SSB
codebook Q37_TO_DAYSCIG
codebook Q45_AL_DAYS
codebook Q64_PA_DAYS
codebook Q68_PA_SEDENTARY
codebook Q73_PF_PARUNDERSTOOD
codebook Q74_PF_PARHMWORK
codebook Q75_PF_PARFREE
codebook Q76_PF_PARTHINGS

* Mengubah nama variabel (rename) agar lebih ringkas
rename Q1_DE_AGE            usia
rename Q2_DE_SEX            jk
rename Q6_DB_FRUIT          buah
rename Q7_DB_VEG            sayur
rename Q9_DB_SSB            minuman
rename Q37_TO_DAYSCIG       rokok
rename Q45_AL_DAYS          alkohol
rename Q64_PA_DAYS          aktivitas
rename Q68_PA_SEDENTARY     sedentary
rename Q73_PF_PARUNDERSTOOD pemahaman
rename Q74_PF_PARHMWORK     pengawasan
rename Q75_PF_PARFREE       pemantauan
rename Q76_PF_PARTHINGS     privasi


* ------------------------------------------------------------------------------
* 2. IDENTIFIKASI MISSING DATA & PENENTUAN SUBPOPULASI ANALISIS
* ------------------------------------------------------------------------------
misstable summarize usia jk buah sayur minuman rokok alkohol aktivitas ///
                    sedentary pemahaman pengawasan pemantauan privasi

egen miss_ptm = rowmiss(buah sayur minuman rokok alkohol aktivitas sedentary)
egen miss_ot  = rowmiss(pemahaman pengawasan pemantauan privasi)

tab miss_ptm
tab miss_ot

* Membuat variabel penanda subpopulasi (n = 9.108 dari total 10.059 responden)
gen include_analisis = 1
replace include_analisis = 0 if miss_ptm > 0
replace include_analisis = 0 if miss_ot  > 0
replace include_analisis = 0 if missing(usia)
replace include_analisis = 0 if missing(jk)

label define lbl_include 0 "Dikeluarkan (missing)" 1 "Masuk analisis"
label values include_analisis lbl_include
tab include_analisis


* ------------------------------------------------------------------------------
* 3. PENGKODEAN ULANG VARIABEL (DATA TRANSFORMING)
* ------------------------------------------------------------------------------
* 3a. Tujuh Komponen Faktor Risiko Perilaku PTM (0 = Tidak Berisiko, 1 = Berisiko)
label define lbl_biner 0 "Tidak Berisiko" 1 "Berisiko"

recode rokok (1=0) (2/7=1), gen(r_rokok)
label values r_rokok lbl_biner

recode alkohol (1=0) (2/7=1), gen(r_alkohol)
label values r_alkohol lbl_biner

recode buah (5/7=0) (1/4=1), gen(r_buah)
label values r_buah lbl_biner

recode sayur (6/7=0) (1/5=1), gen(r_sayur)
label values r_sayur lbl_biner

recode minuman (1/3=0) (4/7=1), gen(r_minuman)
label values r_minuman lbl_biner

recode aktivitas (6/8=0) (1/5=1), gen(r_aktivitas)
label values r_aktivitas lbl_biner

recode sedentary (1/2=0) (3/6=1), gen(r_sedentary)
label values r_sedentary lbl_biner

* 3b. Skor Komposit & Kategorisasi Akumulasi Faktor Risiko PTM
gen skor_risiko = r_buah + r_sayur + r_minuman + r_rokok + r_alkohol + r_aktivitas + r_sedentary
replace skor_risiko = . if include_analisis == 0

gen ptm_biner = (skor_risiko >= 5) if !missing(skor_risiko)
label define lbl_ptm 0 "Bukan tinggi (0-4)" 1 "Tinggi (5-7)"
label values ptm_biner lbl_ptm

* 3c. Empat Dimensi Hubungan Orang Tua-Remaja (0 = Rendah, 1 = Tinggi)
label define lbl_dukungan 0 "Rendah" 1 "Tinggi"

recode pengawasan (1/3=0) (4/5=1), gen(r_pengawasan)
label values r_pengawasan lbl_dukungan

recode pemahaman (1/3=0) (4/5=1), gen(r_pemahaman)
label values r_pemahaman lbl_dukungan

recode pemantauan (1/3=0) (4/5=1), gen(r_pemantauan)
label values r_pemantauan lbl_dukungan

recode privasi (3/5=0) (1/2=1), gen(r_privasi)
label values r_privasi lbl_dukungan

* 3d. Variabel Perancu (Usia & Jenis Kelamin)
gen usia_kat = .
replace usia_kat = 1 if usia >= 1 & usia <= 3
replace usia_kat = 2 if usia >= 4 & usia <= 8
label define lbl_usia 1 "Remaja Awal (11-13)" 2 "Remaja Pertengahan (14-18)"
label values usia_kat lbl_usia


* ------------------------------------------------------------------------------
* 4. DEKLARASI DESAIN SURVEI KOMPLEKS (COMPLEX SURVEY DESIGN)
* ------------------------------------------------------------------------------
svyset psu [pweight=weight], strata(stratum)


* ------------------------------------------------------------------------------
* 5. ANALISIS UNIVARIAT
* (Frekuensi tidak terbobot [n] dan persentase terbobot [%*])
* ------------------------------------------------------------------------------
* 5a. Karakteristik Demografi
tab usia_kat if include_analisis == 1
svy, subpop(include_analisis): tab usia_kat, percent ci format(%7.2f)

tab jk if include_analisis == 1
svy, subpop(include_analisis): tab jk, percent ci format(%7.2f)

* 5b. Tujuh Faktor Risiko Perilaku PTM
tab r_rokok if include_analisis == 1
svy, subpop(include_analisis): tab r_rokok, percent ci format(%7.2f)

tab r_alkohol if include_analisis == 1
svy, subpop(include_analisis): tab r_alkohol, percent ci format(%7.2f)

tab r_buah if include_analisis == 1
svy, subpop(include_analisis): tab r_buah, percent ci format(%7.2f)

tab r_sayur if include_analisis == 1
svy, subpop(include_analisis): tab r_sayur, percent ci format(%7.2f)

tab r_minuman if include_analisis == 1
svy, subpop(include_analisis): tab r_minuman, percent ci format(%7.2f)

tab r_aktivitas if include_analisis == 1
svy, subpop(include_analisis): tab r_aktivitas, percent ci format(%7.2f)

tab r_sedentary if include_analisis == 1
svy, subpop(include_analisis): tab r_sedentary, percent ci format(%7.2f)

* 5c. Empat Dimensi Hubungan Orang Tua-Remaja
tab r_pengawasan if include_analisis == 1
svy, subpop(include_analisis): tab r_pengawasan, percent ci format(%7.2f)

tab r_pemahaman if include_analisis == 1
svy, subpop(include_analisis): tab r_pemahaman, percent ci format(%7.2f)

tab r_pemantauan if include_analisis == 1
svy, subpop(include_analisis): tab r_pemantauan, percent ci format(%7.2f)

tab r_privasi if include_analisis == 1
svy, subpop(include_analisis): tab r_privasi, percent ci format(%7.2f)

* 5d. Skor Komposit & Kategori Akumulasi Faktor Risiko PTM
tab skor_risiko if include_analisis == 1
svy, subpop(include_analisis): tab skor_risiko, percent ci format(%7.2f)

summarize skor_risiko if include_analisis == 1, detail
sktest skor_risiko if include_analisis == 1

svy, subpop(include_analisis): mean skor_risiko
estat sd

tab ptm_biner if include_analisis == 1
svy, subpop(include_analisis): tab ptm_biner, percent ci format(%7.2f)


* ------------------------------------------------------------------------------
* 6. ANALISIS BIVARIAT (RAO-SCOTT CHI-SQUARE & CRUDE OR)
* ------------------------------------------------------------------------------
* 6a. Pengawasan Akademik vs Akumulasi Faktor Risiko PTM
tab r_pengawasan ptm_biner if include_analisis == 1, row
svy, subpop(include_analisis): tab r_pengawasan ptm_biner, row pearson
svy, subpop(include_analisis): logit ptm_biner ib0.r_pengawasan, or

* 6b. Pemahaman Masalah vs Akumulasi Faktor Risiko PTM
tab r_pemahaman ptm_biner if include_analisis == 1, row
svy, subpop(include_analisis): tab r_pemahaman ptm_biner, row pearson
svy, subpop(include_analisis): logit ptm_biner ib0.r_pemahaman, or

* 6c. Pemantauan Waktu Luang vs Akumulasi Faktor Risiko PTM
tab r_pemantauan ptm_biner if include_analisis == 1, row
svy, subpop(include_analisis): tab r_pemantauan ptm_biner, row pearson
svy, subpop(include_analisis): logit ptm_biner ib0.r_pemantauan, or

* 6d. Penghormatan Privasi vs Akumulasi Faktor Risiko PTM
tab r_privasi ptm_biner if include_analisis == 1, row
svy, subpop(include_analisis): tab r_privasi ptm_biner, row pearson
svy, subpop(include_analisis): logit ptm_biner ib0.r_privasi, or


* ------------------------------------------------------------------------------
* 7. UJI KORELASI, MULTIKOLINEARITAS, & ANALISIS MULTIVARIAT (ADJUSTED OR)
* ------------------------------------------------------------------------------
* Matriks korelasi berpasangan antar 4 dimensi hubungan orang tua-remaja
pwcorr r_pengawasan r_pemahaman r_pemantauan r_privasi if include_analisis == 1, sig

* Pemeriksaan multikolinearitas (VIF)
quietly regress ptm_biner r_pengawasan r_pemahaman r_pemantauan r_privasi i.usia_kat i.jk if include_analisis == 1
estat vif

* Model Regresi Logistik Ganda Berbasis Survei Kompleks (Model Akhir)
svy, subpop(include_analisis): logit ptm_biner ib0.r_pengawasan ib0.r_pemahaman ib0.r_pemantauan ib0.r_privasi i.usia_kat i.jk, or

* Uji kesesuaian model (Archer-Lemeshow goodness-of-fit test)
estat gof


* ------------------------------------------------------------------------------
* 8. ANALISIS TAMBAHAN & SENSITIVITAS TITIK POTONG (CUT-OFF)
* ------------------------------------------------------------------------------
* 8a. Proporsi kumulatif pada berbagai titik potong skor (3 sampai 6)
forvalues k = 3/6 {
    gen byte c`k' = (skor_risiko >= `k') if !missing(skor_risiko)
    quietly svy, subpop(include_analisis): mean c`k'
    local pct = 100 * _b[c`k']
    di as text "Skor >= `k' : " %5.2f `pct' "%"
    tab c`k' if include_analisis == 1
    drop c`k'
}

* 8b. Perbandingan distribusi Observed vs Expected (jika 7 perilaku independen)
quietly svy, subpop(include_analisis): mean r_buah r_sayur r_minuman r_rokok r_alkohol r_aktivitas r_sedentary
matrix P = e(b)

mata:
p = st_matrix("P")
d = 1
for (i=1; i<=cols(p); i++) {
    d = (d, 0)*(1-p[i]) + (0, d)*p[i]
}
st_matrix("EXPD", d)
end

matrix OBS = J(1,8,.)
forvalues k = 0/7 {
    capture drop tmp
    gen byte tmp = (skor_risiko == `k') if !missing(skor_risiko)
    quietly svy, subpop(include_analisis): mean tmp
    local j = `k' + 1
    matrix OBS[1,`j'] = el(e(b),1,1)
    drop tmp
}

di as text _n "Skor   Observed%   Expected%   O/E"
forvalues k = 0/7 {
    local j = `k' + 1
    local o = 100 * OBS[1,`j']
    local e = 100 * EXPD[1,`j']
    di as text %4.0f `k' "   " %8.2f `o' "   " %8.2f `e' "   " %6.2f `o'/`e'
}

* 8c. Sensitivitas hasil multivariat pada cut-off skor >=4, >=5, dan >=6
* (Catatan: Memerlukan paket tambahan 'estout' -> ssc install estout)
eststo clear
foreach k in 4 5 6 {
    capture drop y_cut`k'
    gen y_cut`k' = (skor_risiko >= `k') if !missing(skor_risiko)
    foreach x in r_pengawasan r_pemahaman r_pemantauan r_privasi {
        eststo c`k'_`x': svy, subpop(include_analisis): logit y_cut`k' ib0.`x' i.usia_kat i.jk
    }
}
foreach x in r_pengawasan r_pemahaman r_pemantauan r_privasi {
    esttab c4_`x' c5_`x' c6_`x', eform b(2) ci(2) keep(1.`x') ///
           mtitles("Skor >=4" "Skor >=5" "Skor >=6") title("`x'")
}

* Simpan dataset hasil olah (diabaikan oleh .gitignore)
save "data/gshs_indonesia_2023_cleaned.dta", replace
