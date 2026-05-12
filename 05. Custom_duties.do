

/*==============================================================================
 The Gambia Custom Duties
 Author: Madi Mangan
 Date: OCtober 2024
 Version: 1.0

 Notes: 
	* this is a simulation dofile for custom duties in the Gambia. it is run after the presimulation (only for the first time)
	

*========================================================================================*/



use "$presim/05_purchases_hhid_codpr.dta", clear
		merge m:1 hhid using "$presim/01_menages.dta" , nogen keepusing(hhweight)
		collapse (sum) depan [iw=hhweight], by(codpr) 
		
		
		
/*==================================================================
-------------------------------------------------------------------*
* 01. Computing direct effects of Custom Duties
-------------------------------------------------------------------*
===================================================================*/
noi dis as result " 1. direct effect of Custom duties"		


		clear
		gen codpr=.
		gen custom=.
		gen imported=.
		local i=1
		foreach prod of global products {
			set obs `i'
			qui replace codpr	 = `prod' in `i'
			qui replace custom      = ${customrate_`prod'} if codpr==`prod' in `i'
			qui replace imported = ${vatimport_`prod'}	   if codpr ==`prod' in `i'
			local i=`i'+1
		}
		tempfile CUSTOMrates
		save `CUSTOMrates'
		
		
		if $devmode== 1 {
			use "$presim/05_netteddown_expenses_SY.dta", clear 
		}
		else{
			use `05_netteddown_expenses_SY'
		}

		global depan achats_sans_subs

	

		merge m:1 codpr using `CUSTOMrates', nogen keep(1 3) 

		replace custom = 0 if imported ==0
		gen Custom = achats_net * custom

********************************************************* ********************************************************* ***********************************************
* 02.		Income definition
********************************************************* ********************************************************* ***********************************************		
		
		gen achats_avec_CD = (achats_net + Custom)
		gen dif4 = achats_net - achats_avec_CD
		tab codpr if abs(dif4)>0.0001
		
*We are interested in the detailed long version, to continue the confirmation process with Exises

		if $devmode== 1 {
			save "$tempsim/Custom_verylong.dta", replace
		}
		tempfile Custom_verylong
		save `Custom_verylong'		

********************************************************* ********************************************************* ***********************************************
* 03.		Data by household
********************************************************* ********************************************************* ***********************************************		
*Finally, we are only interested in the per-household amounts, so we will collapse the database:	
		
		collapse (sum) Custom achats_net achats_avec_CD, by(hhid)

		if $devmode== 1 {
			save "${tempsim}/custom_duties.dta", replace
		}

		tempfile Custom_duties
		save `Custom_duties'	
