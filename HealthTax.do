

/*==============================================================================*\
 GAMSIM - Presentation do-file 
 To do: Create presentation figures and tables on Excises
 Authors: Madi Mangan 
 Start Date: September 2024
 Update Date: 25th Sept 2024
 
\*==============================================================================*/





// set directories
	global xls_out    	"${path}/Health_tax/Figures_HealthTax2_GMB.xlsx" 
	global xls_sn "${path}/03_Tool/SN_Sim_tool_VI_GMB_2.xlsx"
	
	global numscenarios	5
	global proj_1		"Excises_ref" 
	global proj_2		"Excises_singood"
	global proj_3		"Excises_sinTax"
	global proj_4 		"Excises_Recycled"
	global proj_5		"Health_BH"

	global policy		"excise_taxes"
	
	global country 		"GMB"
	
	if ("$country" == "SEN") {
		global numscenarios	5
		global proj_1 "Ref_2021"
		global proj_2 "Only_sin_goods"
		global proj_3 "Double_sin_goods"
		global proj_4 "Double_sin_goods_cover"
		global proj_5 "Double_sin_goods_behav"
		
		global xls_sn   	"${path}/Health_tax/SN_Sim_tool_VII_HealthTaxes_SEN" 
		global xls_out    	"${path}/Health_tax/Figures_HealthTax2_SEN.xlsx" 
	}
	
	if ("$country" == "MRU") {
		global xls_sn   	"${path}/Health_tax/SN_Sim_tool_VI_MRU" 
		global xls_out    	"${path}/Health_tax/Figure12_Results_MRU.xlsx" 
	}
	
	
	
/*-------------------------------------------------------/
	1. Names
/-------------------------------------------------------*/

*----- Scenarios
forvalues scenario = 1/$numscenarios {
	
	clear
	set obs 1
	
	gen scenario = `scenario'
	gen name = "${proj_`scenario'}"
	
	tempfile name_`scenario'
	save `name_`scenario'', replace
}

clear
forvalues scenario = 1/$numscenarios {
	append using `name_`scenario''
}

export excel "$xls_out", sheet(Scenarios) first(variable) sheetreplace cell(A1)
	
	
/*-------------------------------------------------------/
	2. Marginal Contributions
/-------------------------------------------------------*/

	global variable 	"ymp" // Only one
	global reference 	"zref" // Only one

forvalues scenario = 1/$numscenarios {
	
	import excel "$xls_sn", sheet("all${proj_`scenario'}") firstrow clear 
	
	* Total values
	local len : word count $policy
	
	sum value if measure == "fgt0" & variable == "${variable}_pc" & reference == "$reference"
	global pov0 = r(mean)
	 
	sum value if measure == "fgt1" & variable == "${variable}_pc" & reference == "$reference"
	global pov1 = r(mean) 
	 
	sum value if measure == "gini" & variable == "${variable}_pc"
	global gini1 = r(mean)
	
	* Variables of interest
	gen keep = 0
	global policy2 	"" 
	foreach var in $policy {
		replace keep = 1 if variable == "${variable}_inc_`var'"
		global policy2	"$policy2 v_`var'_pc_${variable}" 
	}	
	
	keep if keep == 1
	
	keep if inlist(measure, "fgt0", "fgt1", "gini") 
	keep if inlist(reference, "$reference", "") 
	
	* Order the results
	gen o_variable = ""
	local len : word count $policy
	forvalues i = 1/`len' {
		local v : word `i' of $policy
		replace o_variable = "`i'_`v'"  if variable == "${variable}_inc_`v'"
	}
	
	ren value val_
	keep o_variable measure val_
	gsort o_variable
	
	reshape wide val_, i(o_variable) j(measure, string)
	
	gen gl_fgt0 = $pov0
	gen gl_fgt1 = $pov1
	gen gl_gini = $gini1
	
	tempfile mc
	save `mc', replace

*-----  Kakwani	
	import excel "$xls_sn", sheet("conc${variable}_${proj_`scenario'}") firstrow clear 
	
	keep ${variable}_centile_pc ${variable}_pc $policy
	keep if ${variable}_centile_pc == 999
	
	ren * var_*
	ren var_${variable}_centile_pc income_centile_pc
	ren var_${variable}_pc income_pc
	
	reshape long var_, i(income_centile_pc) j(variable, string)
	ren var_ value_
	
	* Order the results
	gen o_variable = ""
	local len : word count $policy
	forvalues i = 1/`len' {
		local v : word `i' of $policy
		replace o_variable = "`i'_`v'"  if variable == "`v'_pc"
	}

	keep o_variable income_pc value_
	ren value value_k

	merge 1:1 o_variable using `mc', nogen
	
	gen scenario = `scenario'
	
	ren * cat_*
	ren (cat_scenario cat_o_variable) (scenario variable)
	
	reshape long cat_ , i(scenario variable) j(cat, string)
	
	gen var = substr(variable, 3, length(variable))
	drop variable
	
	reshape wide cat_ , i(scenario cat) j(var, string)

	ren * (scenario indic $policy)
	
	tempfile pov_`scenario'
	save `pov_`scenario'', replace
}	

clear
forvalues scenario = 1/$numscenarios {
	append using `pov_`scenario''
}

export excel "$xls_out", sheet(Marginal) first(variable) sheetmodify /* sheetreplace */

/*-------------------------------------------------------/
	3. Relative Incidence
/-------------------------------------------------------*/

	global income 	"ymp" // yd, ymp

forvalues scenario = 1/$numscenarios {

	import excel "$xls_sn", sheet("all${proj_`scenario'}") firstrow clear 
 
	keep if measure=="netcash" 
	gen keep = 0

	global policy2 	""
	foreach var in $policy {
		replace keep = 1 if variable == "`var'_pc"
		global policy2	"$policy2 v_`var'_pc_${income}" 
	}	
	
	keep if keep ==1 

	if ("$country" == "SEN") {
		gen sol = ""
			replace sol = "1" if deciles_pc =="1" 
			replace sol ="2" if deciles_pc== "2" 
			replace sol ="3" if deciles_pc== "3" 
			replace sol ="4" if deciles_pc== "4" 
			replace sol ="5" if deciles_pc== "5" 
			replace sol ="6" if deciles_pc== "6" 
			replace sol ="7" if deciles_pc== "7" 
			replace sol ="8" if deciles_pc== "8"
			replace sol ="9" if deciles_pc== "9"
			replace sol ="10" if deciles_pc== "10"
	drop deciles_pc 
	ren sol deciles_pc
	}
	
	
	cap destring deciles_pc, replace
	drop if deciles_pc ==. & yd_deciles_pc ==. 
	replace variable=variable+"_ymp" if deciles_pc!=.
	replace variable=variable+"_yd" if deciles_pc==.

	egen decile=rowtotal(yd_deciles_pc deciles_pc)

	keep decile variable value
	rename value v_

	reshape wide v_, i(decile) j(variable) string
	drop if decile ==0
	
	keep decile *_${income}
	gen scenario = `scenario'
	order scenario decile $policy2
	ren (*) (scenario decile $policy)
	
	tempfile inc_`scenario'
	save `inc_`scenario'', replace

}


clear
forvalues scenario = 1/$numscenarios {
	append using `inc_`scenario''
}

export excel "$xls_out", sheet(Incidence) first(variable) sheetmodify cell(A1)


/*-------------------------------------------------------/
	4. Absolute Incidence
/-------------------------------------------------------*/

	global income 	"ymp" // yd, ymp

forvalues scenario = 1/$numscenarios {

	import excel "$xls_sn", sheet("all${proj_`scenario'}") firstrow clear 

	keep if measure=="benefits" 
	gen keep = 0

	global policy2 	""
	foreach var in $policy {
		replace keep = 1 if variable == "`var'_pc"
		global policy2	"$policy2 v_`var'_pc_${income}" 
	}	
	keep if keep ==1 

	cap destring deciles_pc, replace 
	replace variable=variable+"_ymp" if deciles_pc!=.
	replace variable=variable+"_yd" if deciles_pc==.

	egen decile=rowtotal(yd_deciles_pc deciles_pc)

	keep decile variable value
	rename value v_

	reshape wide v_, i(decile) j(variable) string
	drop if decile ==0
	keep decile *_${income}

	foreach var in $policy2 {
		egen ab_`var' = sum(`var')
		gen in_`var' = `var'*100/ab_`var'
	}

	keep decile in_*
	gen scenario = `scenario'
	order scenario, first
	ren (*) (scenario decile $policy)

	
	tempfile inc_`scenario'
	save `inc_`scenario'', replace
	
}


clear
forvalues scenario = 1/$numscenarios {
	append using `inc_`scenario''
}

export excel "$xls_out", sheet(Incidence) first(variable) sheetmodify cell(S1)




/*-------------------------------------------------------/
	5. Poverty and Inequality - Compare Scenarios
/-------------------------------------------------------*/

	global variable 	"yc" // Only one
	global reference 	"zref" // Only one
	
forvalues scenario = 1/$numscenarios {
	
	import excel "$xls_sn", sheet("all${proj_`scenario'}") firstrow clear 
	
	* Total values
	local len : word count $policy
	
	sum value if measure == "fgt0" & variable == "${variable}_pc" & reference == "$reference"
	global pov0 = r(mean)

	sum value if measure == "fgt1" & variable == "${variable}_pc" & reference == "$reference"
	global pov1 = r(mean)
	
	sum value if measure == "gini" & variable == "${variable}_pc"
	global gini1 = r(mean)
	
	
	clear
	set obs 1 
	
	gen gl_fgt0 = $pov0
	gen gl_fgt1 = $pov1
	gen gl_gini = $gini1
	
	gen scenario = `scenario'
	order scenario, first
	
	tempfile pov_`scenario'
	save `pov_`scenario'', replace
	
}	

clear
forvalues scenario = 1/$numscenarios {
	append using `pov_`scenario''
}

export excel "$xls_out", sheet(Poverty) first(variable) sheetmodify 

/*-------------------------------------------------------/
	6. Coverage
/-------------------------------------------------------*/

	global variable 	"ymp" // yd... Only one
	
forvalues scenario = 1/$numscenarios {
	
	local scenario = 1
	import excel "$xls_sn", sheet("all${proj_`scenario'}") firstrow clear 
	
	keep if measure=="coverage" 
	gen keep = 0

	global policy2 	""
	foreach var in $policy {
		replace keep = 1 if variable == "`var'_pc"
		global policy2	"$policy2 v_`var'_pc_${income}" 
	}	
	keep if keep ==1 
	
	replace variable=variable+"_ymp" if deciles_pc!=.
	replace variable=variable+"_yd" if deciles_pc==.

	egen decile=rowtotal(yd_deciles_pc deciles_pc)

	keep decile variable value
	
	rename value v_

	reshape wide v_, i(decile) j(variable) string
	drop if decile ==0
	
	keep decile *_${income}
	gen scenario = `scenario'
	order scenario decile $policy2
	ren (*) (scenario decile $policy)
	
	tempfile cov_`scenario'
	save `cov_`scenario'', replace
	
}	

clear
forvalues scenario = 1/$numscenarios {
	append using `cov_`scenario''
}

export excel "$xls_out", sheet(Coverage) first(variable) sheetmodify 


/*-------------------------------------------------------/
	7. Excises Revenue
/-------------------------------------------------------*/

	if ("$country" == "GMB") global sheetname "Excises_ref Excises_singood Excises_sinTax Excises_Recycled Health_BH"
	if ("$country" == "SEN") global sheetname "Ref_2021 Only_sin_goods Double_sin_goods Double_sin_goods_cover"
	
	global nsim 5
 

	
	* Gen macro for results organization

	global letters "a b c d e f g h i j k l"
	
	gen nsim = length("${sheetname}") - length(subinstr("${sheetname}", " ", "", .)) + 1
	qui sum nsim
	global nsim "`r(mean)'"
	drop nsim
	
	
	* Import and save simulation results
	forvalues i=1/$nsim {	
		
		global var : word `i' of $sheetname
		
		import excel "$xls_sn", sheet("all${var}") firstrow clear
		
		global label : word `i' of $letters
		
		gen sim = `i'
		gen sim_s = "${var}"
		
		tempfile Sim`i'
		save `Sim`i''	
	}


	* Append simulation results
	use `Sim1', clear

	forvalues i = 2/$nsim {
		append using `Sim`i''
	}

	
	save "$data_out/AllSim.dta", replace

		
	use "$data_out/AllSim.dta", clear

	* Names
	global variable "excise_taxes_pc"
	global quintil "1 2 3 4 5"

	replace variable = "a_" + variable if variable == "excise_taxes_pc"

	* Filters
	keep if inlist(variable, "a_excise_taxes_pc")
	keep if measure == "benefits"

	* 1. Grouping by quintil
	cap destring deciles_pc, replace 
	recode deciles_pc (1=1) (2=1) (3=2) (4=2) (5=3) (6=3) (7=4) (8=4) (9=5) (10=5), generate(quintil)

	collapse (sum) value, by(sim variable quintil)

	drop if quintil == 0

	replace value = value/1000000

	* Generate matrix
	global count ""
	global rownames ""
	mat R = J(1,5,.)

	forvalues i=1/$nsim {	
		
		global count "$count A`i' \"
		
		local sim : word `i' of $sheetname
		global rownames "$rownames `sim'_$variable"
		
		tab variable quintil [iw = value] if sim == `i', matcell(A`i')
		
		sum value if sim == `i' & variable == "c_excise_taxes_pc"		
		if (r(max) == 0) mat A`i' = A`i' \ R
	}	

	global count = substr("$count", 1, length("$count")-1)
	
	mat A = $count
	mat colnames A = $quintil 
	*mat rownames A = $rownames

	matlist A

	* Print 
	putexcel set "${xls_out}", sheet("Revenue") modify
	putexcel A1 = ("Revenue") A2 = matrix(A), names

	shell ! "$xls_out"
	
	

	
	
	qwe
	
	// let's try some more descriptives for teh Gambia
	
use "$data_sn/Stata/PART A Section 1_2_3_4_6-Individual level.dta", clear 	
	/// ---___---____------___---____--- Marginal contributions  of Excises ---___---__---___// 

*Figure of marginal contributions
			 import excel "$xls_sn", sheet(allRef_Exc_2020_GMB) firstrow clear 
			 
			 Ref_2021
Only_sin_goods
Double_sin_goods
Double_sin_goods_cover
Double_sin_goods_behav

/*
Mauritania
Ref_MRT
OnlySinGoods
DoubleSinGoods
RevRecSinGoods
DoubleSinGoodsBR
	*/		 
			 import excel "$xls_sn", sheet(allRef_MRT) firstrow clear 
			 import excel "$xls_sn", sheet(allOnlySinGoods) firstrow clear 
			 import excel "$xls_sn", sheet(allDoubleSinGoods) firstrow clear 
			 *import excel "$xls_sn", sheet(allExcises_Recycled) firstrow clear
			 import excel "$xls_sn", sheet(allDoubleSinGoodsBR) firstrow clear
			 
			* Excises_ref Excises_singood Excises_sinTax Excises_Recycled

			 ** effects on poverty - Poverty Prevalence
			 // total
			sum value if concat=="ymp_pc_fgt0_zref_ymp_."
			assert r(N)==1
			local pre = r(mean)
			sum value if concat=="ymp_inc_excise_taxes_fgt0_zref_ymp_."
			assert r(N)==1
			local post = r(mean)
			local effect_1 = round(100*(`post'-`pre'),0.0001)
			 
			 ** effect on inequality - GINI
			 // total
			sum value if concat=="ymp_pc_gini__ymp_."
			assert r(N)==1
			local pre = r(mean)
			sum value if concat=="ymp_inc_excise_taxes_gini__ymp_."
			assert r(N)==1
			local post = r(mean)
			local effect_2 = round(100*(`post'-`pre'),0.0001)

			// poverty gap
			sum value if concat=="ymp_pc_fgt1_zref_ymp_."
			assert r(N)==1
			local pre = r(mean)
			sum value if concat=="ymp_inc_excise_taxes_fgt1_zref_ymp_."
			assert r(N)==1
			local post = r(mean)
			local effect_3 = round(100*(`post'-`pre'),0.0001)

			clear 
			set obs 3
			gen mar =.
			forval n=1/3{
				replace mar = `effect_`n'' in `n'
			}
			* export to excel 
			global cell = "M3"
			export excel using "$xls_out", sheet("Marginal", modify) first(variable) cell($cell ) keepcellfmt
