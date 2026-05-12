/*===========================================================================
Project:            GamSim 2020 Presim Stage
Author:             Madi Mangan
Program Name:       11_Gendered_CEQ.do
---------------------------------------------------------------------------
Creation:           February 2025, Madi Mangan
Modification Date:  February 2025
Comments:     This do-file took alot of wisdom from the SenSimTool prepared by Andres.       
===========================================================================*/

/*------------------------------------------------------------------*/
noi dis "1. Analyze income distribution and work status of women"
/*------------------------------------------------------------------*/

use "$presim/02_income_tax_GMB1.dta", clear 
*use "$presim/03_Incomes_2021.dta", clear
merge 1:1 hhid idnum using "$presim/02_income_tax_GMB_final.dta", nogen keepusing(li oth_inc_ind formal work pay_pit hhweight)
cap drop female

gen inclab_total = li // normally, this should be the sum of all labour income.
replace inclab_total = 0 if formal ==0 // this is only necessary because labour income is estimated, and also for every worker. 
egen  inc_total = rowtotal(li oth_inc_ind)
*egen inc_total = rowtotal(inc1_a inc2_a inc3_a inc4_pension_retraite inc5_pension_veuvage inc6_pension_invalidite inc7_pension_alimentaire inc8_loyers inc9_financiers inc10_autres)


gen female = 				(sex==2)
gen male  = 				(sex==1)

gen female_head = 			(sex==2 & s1q6==1)
gen male_head   = 			(sex==1 & s1q6==1)

gen female_lab = 			(sex==2 & inclab_total>0)
gen male_lab   = 			(sex==1 & inclab_total>0)

gen female_lab_formal = 	(sex==2 & li>0 & formal ==1)
gen male_lab_formal   = 	(sex==1 & li>0 & formal ==1)

gen female_gagnent = 		(sex==2 & inc_total>0)
gen male_gagnent   = 		(sex==1 & inc_total>0)

replace sex =0 if sex ==2 // recode sex to 0 1. 
gen female_inclab = 			inclab_total*(1-sex)
gen male_inclab   = 			inclab_total*(sex)

gen female_inclab_formal = 	inclab*(1-sex)
gen male_inclab_formal = 	inclab*(sex)

gen female_inctotal = 		inc_total*(1-sex)
gen male_inctotal = 		inc_total*(sex)

gen child_und6 = 		(age<6)
gen young_und18 = 		(age<18)
gen elderly_ov60 = 		(age>60)

gen female_ov15 = 			(sex==0 & age>15)
gen male_ov15 = 			(sex==1 & age>15)

gen couple_mono = 			((s1q6==1 | s1q6==2) & s1q11==1)
gen couple_poly = 			((s1q6==1 | s1q6==2) & s1q11>=2)


gen adult 		= 			(age>=15)
// create gender of the maximum income earner. 
		replace inc_total = 0 if inc_total==.
		sort hhid -inc_total
		by hhid: gen max_inc_lb = sex if _n == 1
		by hhid: gen max_inc = inc_total if _n == 1

		
// pay pit by gender, for adults
gen female_pit = (female_ov15 ==1 & pay_pit==1)
gen male_pit   = (male_ov15 ==1	  & pay_pit ==1)		
		
collapse (sum) female* male* adult child_und6 young_und18 pay_pit elderly_ov60 couple* (max) max_inc_lb max_inc, by(district hhid region hhweight hhsize residence)

sum female* male*
tab couple*

/*------------------------------------------------------------------*/
noi dis "1. Generate categorical variables for gendered analysis"
/*------------------------------------------------------------------*/

//Measure 1: household head

gen 	hh_head = 1 	if female_head==1
replace hh_head = 2 	if male_head==1

// Measure 2: Composition démographique

gen 	class_demog = 1 if couple_mono==2 & child_und6==0 				// Couple without children (<6 years)
replace class_demog = 2 if couple_mono==2 & child_und6>0 				// Couple with children (<6 yeah)
replace class_demog = 3 if couple_poly>=2 									// Famille polygamique
replace class_demog = 3 if couple_poly==1 & couple_mono>=2					// Famille polygamique
replace class_demog = 3 if couple_mono==3									// Famille polygamique
replace class_demog = 4 if female_ov15>male_ov15 & class_demog==.		// Autres, majorité de femmes
replace class_demog = 5 if female_ov15<male_ov15 & class_demog==.		// Autres, majorité d'hommes
replace class_demog = 6 if class_demog==.									// Autres, égalité

// Measure 3: Source de revenus

gen 	sex_revenus = 1 if female_inctotal>male_inctotal					// Autres, majorité de femmes
replace sex_revenus = 2 if female_inctotal==male_inctotal					// Autres, égalité (inctotal>0)
replace sex_revenus = 3 if female_inctotal<male_inctotal					// Autres, majorité d'hommes
replace sex_revenus = 4 if female_inctotal==0 & male_inctotal==0			// Autres, inctotal=0

gen pondih = hhweight*hhsize


noi dis as result "     -> Copy these percentages to Excel:"
noi{
	tab hh_head [iw=pondih]
	tab hh_head [iw=hhweight]

	tab class_demog [iw=pondih]
	tab class_demog [iw=hhweight]
	
	tab sex_revenus [iw=pondih]
	tab sex_revenus [iw=hhweight]
	
	tab residence [iw=pondih]
	tab residence [iw=hhweight]
}


// T1:	Adults gender majority (15+)
	
	gen T1 =.
		replace T1 = 1 if female_ov15/adult >0.50
		replace T1 = 2 if male_ov15/adult 	>0.50
		replace T1 = 3 if T1 ==.


// T2:	Labor income gender majority 
	egen income 	= rowtotal (female_inctotal male_inctotal)
	gen  T2 		=.
		 replace T2 =1 if female_inctotal/income >0.55
		 replace T2 =2 if male_inctotal/income >0.55
		 replace T2 =4 if income ==0
		 replace T2 =3 if T2 ==.


// T3:	Gender of the highest labor income earner
	gen T3 = max_inc_lb
		replace T3 = 2 if income ==0
	
// T4:	T3_ threshold _60: Gender of those who contribute the most (over 60%) to household labor income 
	gen T4 =.
		replace T4 = 1 if (max_inc/income >0.50 & max_inc_lb ==0)
		replace T4 = 2 if (max_inc/income >0.50 & max_inc_lb ==1)
		replace T4 = 4 if T3 ==2
		replace T4 = 3 if T4 ==.


// T5:	Household Type (Marrital status)
	gen T5 = class_demog
	

// By number of adult by gender 
	gen T6 =. 
		replace T6 = 1 if female_ov15>male_ov15
		replace T6 = 2 if female_ov15<male_ov15
		replace T6 = 0 if female_ov15==male_ov15


keep hhid hh_head class_demog sex_revenus residence region T* pay_pit female_ov15 male_ov15 male_pit female_pit

tempfile 11_GenderVariables
save `11_GenderVariables'

use "$presim/01_menages.dta", clear

merge 1:1 hhid using `11_GenderVariables', nogen keep(mat)

// define measures
gen yd_quintiles_pc = floor((ndecil+1)/2)
gen bottom60 = yd_quintiles_pc <=2

noi dis as result "     -> Copy these percentages to methodogical note:"
noi {
	tab T1 [iw=hhweight]
	tab T2 [iw=hhweight]
	tab T3 [iw=hhweight]
	tab T4 [iw=hhweight]
	tab T5 [iw=hhweight]
	tab T6 [iw=hhweight]

// by Quintiles	
	tab T1 yd_quintiles_pc [iw=hhweight], col
	tab T2 yd_quintiles_pc [iw=hhweight], col 
	tab T3 yd_quintiles_pc [iw=hhweight], col 
	tab T4 yd_quintiles_pc [iw=hhweight], col 
	tab T5 yd_quintiles_pc [iw=hhweight], col 
	tab T6 yd_quintiles_pc [iw=hhweight], col

// by residence	
	tab T1 residence [iw=hhweight], col
	tab T2 residence [iw=hhweight], col 
	tab T3 residence [iw=hhweight], col 
	tab T4 residence [iw=hhweight], col 
	tab T5 residence [iw=hhweight], col
	tab T6 residence [iw=hhweight], col
	
// by bottom 60	
	tab T1 bottom60 [iw=hhweight], col
	tab T2 bottom60 [iw=hhweight], col 
	tab T3 bottom60 [iw=hhweight], col 
	tab T4 bottom60 [iw=hhweight], col 
	tab T5 bottom60 [iw=hhweight], col
	tab T6 bottom60 [iw=hhweight], col
	
}


gen pondih = hhweight*hhsize
	tab T1 [iw=pondih]
	tab T2 [iw=pondih]
	tab T3 [iw=pondih]
	tab T4 [iw=pondih]
	tab T5 [iw=pondih]
	tab T6 [iw=pondih]
	

compress
sort hhid, stable


/*
if $check_old_files == 1 {
	cf _all using "$presim/02_Menages_2021.dta"
	if `r(Nsum)' == 0 {
		noi dis as text " ---> No changes from previous baseline in Menages (02, 08 and 11)"
	}
	else {
		noi cf _all using "$presim/02_Menages_2021.dta", all verbose
	}
}
*/
save "$presim/01_Menages_2025.dta", replace


// Share of adult workers who pay Pit by decides and geneder. 
collapse pay_pit male_pit female_pit female_ov15 male_ov15 [iw=hhweight], by(yd_quintiles_pc)
