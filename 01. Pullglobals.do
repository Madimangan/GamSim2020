
*--------------------------------------------------------------------------------
*--------------------------------------------------------------------------------
* Program: Program for the Impact of Fiscal Reforms
* Author: Julieth Pico 
				
 * Date: August 2019
* Version: 2.0 Madi Mangan
	*- Reduce the reading of direct taxes from 40 sect to 2 secs by loading only one sheet
	*- Added a cap in the amount of childs from which a househodl can receive tax credits
	
*--------------------------------------------------------------------------------

	*==================================================================================
	dis "=================  Settings 	==============="
	*==================================================================================

	import excel "$xls_out", sheet(settingshide) first clear

	levelsof cat, local(params)
	foreach z of local params {
		levelsof value  if cat=="`z'", local(val)
		global `z' `val'
	}
		
	destring value , force replace
	mkmat value ,  mat(settings)

	if ("`c(username)'"=="gabriellombomoreno") global scenario_name_save = "$scenario_name_save2"

	noi di "$scenario_name_save"
	
	
	
	*==================================================================================
	dis "=================  Indirect Taxes 	==============="
	*==================================================================================
	
	import excel "$xls_sn", sheet("IO_percentage") firstrow clear
	save "$presim/IO_percentage.dta", replace

	drop pourcentage
	egen tag = tag(codpr)

	keep if tag ==1

	save "$presim/IO_sector.dta", replace

	
	import excel "$xls_sn", sheet("TVA_aux_params") firstrow clear
	levelsof globalname, local(globales)
	foreach z of local globales {
		levelsof globalcontent if globalname=="`z'", local(val)
		global `z' `val'
	}
	
	
	* Fixed sectors. To move to excel file...
	
	if ("$country" == "MRT") {
		global sect_fixed "8 9" // 8 9
	}
	if ("$country" == "SEN") {
		global sect_fixed "22 32 33 34 13"
	}
	if ("$country" == "GMB") {
		global sect_fixed "22 32 33 34 13"
	}
		
	*if $TVA_simplified == 0{
		import excel "$xls_sn", sheet("TVA_raw_$country") firstrow clear
		drop produit
		drop if codpr==.
		recode elasticities (.=0)
		tempfile VAT_original
		save `VAT_original'
		levelsof codpr, local(products)
		global products "`products'"
		foreach z of local products {
			*dis `z'
			levelsof TVA          if codpr==`z', local(vatrate)
			global vatrate_`z' `vatrate'
			levelsof formelle     if codpr==`z', local(vatform)
			global vatform_`z' `vatform'
			levelsof exempted     if codpr==`z', local(vatexem)
			global vatexem_`z' `vatexem'
			levelsof elasticities if codpr==`z', local(vatelas)
			global vatelas_`z' `vatelas'
			levelsof imported if codpr==`z', local(vatimport)
			global vatimport_`z' `vatimport'
		}
	
	
	
	*==================================================================================
	dis "==============              Custom Duties         					==========="
	*==================================================================================
	    import excel "$xls_sn", sheet("custom_raw") firstrow clear
		drop if codpr==.
		recode elasticities (.=0)
		tempfile CUS_original
		save `CUS_original'
		levelsof codpr, local(products)
		global products "`products'"
		foreach z of local products {
			*dis `z'
			levelsof custom          if codpr==`z', local(customrate)
			global customrate_`z' `customrate'
		}
	
	*==================================================================================
	dis "==============              Excises Taxes         					==========="
	*==================================================================================
	
		import excel "$xls_sn", sheet(Excises_raw) first clear
		
		keep Produit cat Taux codpr_read elas ref
		
		*replace Produit=lower(Produit)
		levelsof cat, local (products)
		foreach p of local products {
								
			levelsof Taux if cat=="`p'", local(tholds_`p')
			global taux_`p' `tholds_`p''
			levelsof elas if cat=="`p'", local(tholds_`p')
			global elas_`p' `tholds_`p''
			levelsof ref if cat=="`p'", local(tholds_`p')
			global ref_`p' `tholds_`p''
			
			levelsof codpr_read if cat=="`p'", local(tholds_`p')
			global codpr_read_`p' `tholds_`p''
			
			*levelsof Produit if cat=="`p'", local(tholds_`p')
			*global prod_label_`p' `tholds_`p''		
		}	
		
		split cat, p("_")
		destring cat2, replace force
		sum cat2 if cat1 == "ex"
		global n_excises_taux "`r(max)'"
     
	 
	    
		*==================================================================================
		dis "=================   Social Security Contributions	==============="
		*==================================================================================
																				  
		qui {
			import excel "$xls_sn", sheet(SecSocial_raw) first clear
			tempfile sante_raaw_dta
			save `sante_raaw_dta', replace 

			levelsof Regime, local(tholds)
			global tholdsAFAS "`tholds'"
			foreach z of local tholds {
				levelsof Rate if Regime=="`z'", local(AFASRate`z')
				global `z'_Rate `AFASRate`z''
				levelsof Max if Regime=="`z'", local(AFASMax`z')
				global `z'_Max `AFASMax`z''
			}
		}
			
		
		
		
		*==================================================================================
		dis "==============            Electricity Subsidies  					==========="
		*==================================================================================


		import excel "$xls_sn", sheet(elect_raw) first clear // for simulation with new tariff in 2024
		import excel "$xls_sn", sheet(Subvention_electricite_raw) first clear
		
		levelsof Autresname, local(params)
		foreach z of local params {
			levelsof Autresvalue  if Autresname=="`z'", local(val)
			global `z' `val'
		}
		
		drop if Tariff=="."
		
		*gen namevar = Threshold+"_"+Type
		tempfile electricite_raw_dta
		save `electricite_raw_dta', replace 

		levelsof Type, local(types)
		global typesElec "`types'"
		foreach t of local types {
			levelsof Threshold if Type=="`t'", local(tholds)
			global tholdsElec`t' "`tholds'"
			foreach z of local tholds {
				levelsof Max  if Threshold=="`z'" & Type=="`t'", local(Max`z')
				global Max`z'_`t' `Max`z''
				levelsof Subvention  if Threshold=="`z'" & Type=="`t'", local(Subvention`z') 
				global Subvention`z'_`t' `Subvention`z''
				levelsof Tariff  if Threshold=="`z'" & Type=="`t'", local(Tariff`z') 
				global Tariff`z'_`t' `Tariff`z''
			}
		}
		
	
	
	*==================================================================================
	dis "==============            Fuel Subsidies       					==========="
	*==================================================================================

		

		import excel "$xls_sn", sheet(fuel_raw) first clear // for simulation with new tariff in 2024
		import excel "$xls_sn", sheet(Subvention_fuel_raw) first clear
		levelsof fuels, local(fuels)
		global typesFuels "`fuels'"
		foreach z of local fuels {
			levelsof market_price  if fuels=="`z'" , local(Mp`z')
			global mp_`z' `Mp`z''
			levelsof subsidized_price  if fuels=="`z'" , local(sub`z')
			global sp_`z' `sub`z''
			levelsof subsidy_perc  if fuels=="`z'" , local(sr`z')
			global sr_`z' `sr`z''
			levelsof initial_price  if fuels=="`z'" , local(ip`z')
			global ip_`z' `ip`z''
			levelsof pond_men_  if fuels=="`z'" , local(pmen`z')
			global pond_men_`z' `pmen`z''
			levelsof pond_ent_  if fuels=="`z'" , local(pent`z')
			global pond_ent_`z' `pent`z''
		}
	
	
	
	*==================================================================================
	dis "==============            Fertilizer Subsidies       			   ==========="
	*==================================================================================
	*import excel "$xls_sn", sheet(fertilizer_raw) first clear
	
	
	
	
	*==================================================================================
	dis "==============            RNU  					=========================="
	*==================================================================================
	
	import excel "$xls_sn", sheet(RNU_raw) first clear
		levelsof globalname, local(globales)
		foreach z of local globales {
			levelsof globalval if globalname=="`z'", local(val)
			global `z' `val'
		}
	
	
	
	*==================================================================================
	dis "==============                Direct Transfers     				==========="
	*==================================================================================

	qui {

		**** Programme National de Bourses de Sécurité Familiale 

		import excel "$xls_sn", sheet(PNBSF_raw) first clear
		drop if 	departement ==.		
		tempfile department
		save `department'
		save "$tempsim/departments.dta", replace 
									 

		**** School Cantines

		import excel "$xls_sn", sheet(Cantine_scolaire_raw) first clear
		drop if Region ==.
		ren Region region
		tempfile cantine
		save `cantine'
		save "$tempsim/cantine.dta", replace 
												
		
		
		**** University Scholarships
		
		import excel "$xls_sn", sheet(Bourse universitaire_raw) first clear

		levelsof Type, local(type) clean
		global TypeBourseUniv `type'
		foreach z of local type {
			levelsof Beneficiaires if Type=="`z'", local(Bourse_Beneficiaire`z')
			global Bourse_Beneficiaire`z' `Bourse_Beneficiaire`z''
			levelsof montant if Type=="`z'", local(Bourse_montant`z')
			global Bourse_montant`z' `Bourse_montant`z''
		}
	}
	
	
	
	*==================================================================================
	dis "==============                In-Kind Transfers     				==========="
	*==================================================================================
	
	
	**** Education

		preserve
		import excel "$xls_sn", sheet(education_raw) first clear

		levelsof Niveau, local(Niveau) clean
		global Education `Niveau'
		foreach z of local Niveau {
			levelsof Montant if Niveau=="`z'", local(Edu_montant`z')
			global Edu_montant`z' `Edu_montant`z''
			
		}
		restore
		
	
	****  CMU & Health
		
		import excel "$xls_sn", sheet(CMU_raw) first clear
		preserve
		drop if Programme =="Assurance_maladie"
		levelsof Programme, local(CMU) clean
		global Programme_CMU `CMU'
		foreach z of local CMU {
			levelsof Beneficiaires if Programme=="`z'", local(CMU_b_`z')
			global CMU_b_`z' `CMU_b_`z''
			levelsof Montant if Programme=="`z'", local(CMU_m_`z')
			global CMU_m_`z' `CMU_m_`z''
		}
		restore
		keep if Programme =="Assurance_maladie"
		levelsof Programme, local(Programme) clean
		global Sante `Programme'
		foreach z of local Programme{
			levelsof Montant if Programme=="`z'", local(Montant_`z')
			global Montant_`z' `Montant_`z''
			
		}
		 keep Beneficiaires Montant Programme
		



if ("`c(username)'"=="manganm") global save_scenario = "$save_scenario2"


if $save_scenario ==1{
	global c:all globals

	macro list c

	clear
	gen globalname=""
	gen globalcontent=""
	local n=1
	foreach glob of global c{
		dis `"`glob' = ${`glob'}"'
		set obs `n'
		replace globalname="`glob'" in `n'
		replace globalcontent=`"${`glob'}"' in `n'
		local ++n
	}

	foreach gloname in c thedo_pre theado thedo xls_sn data_out tempsim presim data_dev data_sn path S_4 S_3 S_level S_ADO S_StataSE S_FLAVOR S_OS S_OSDTL S_MACH save_scenario load_scenario devmode asserts_ref2018{
		cap drop if globalname=="`gloname'"
	}

	export excel "$xls_out", sheet("p_${scenario_name_save}") sheetreplace first(variable)
	noi dis "{opt All the parameters of scenario ${scenario_name_save} have been saved to Excel.}"
	
	if $save_dtas ==1 {	
		save "$data_out/params_${scenario_name_save}.dta", replace
		export delimited using "$data_out/params_${scenario_name_save}.csv", replace
	}
	
	*Add saved scenario to list of saved scenarios
	import excel "$xls_out", sheet(legend) first clear cellrange(AH1)
	drop if Scenario_list==""
	expand 2 in -1
	replace Scenario_list="${scenario_name_save}" in -1
	duplicates drop
	gen ord=2
	replace ord=1 if Scenario_list=="Ref_2018"
	replace ord=3 if Scenario_list=="User_def_sce"
	sort ord, stable
	drop ord
	
	export excel "$xls_out", sheet(legend, modify) cell(AH2)
}

 

