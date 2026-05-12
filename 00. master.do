

/*==============================================================================*\
 West Africa Mini Simulation Tool for indirect taxes (VAT)
 Authors: Madi Mangan, 
 Start Date: January 2024
 Update Date: March 2026
 
\*==============================================================================*/
   
	*******************************************************************
	***** GLOBAL PATHS ************************************************
	
	//Users (change this according to your own folder location)	


	global pathdata     "/Users/manganm/Documents/GitHub/Gamsim_2024"
	global path     	"/Users/manganm/Documents/GitHub/Gamsim_2024"
	global thedo     	"/Users/manganm/Documents/GitHub/vat_tool"
	
	global country 		"GMB"
	
	global run_excises 	1		// 1 = run excises policy
	
	* Reading parameters on my country or other countries reference tool
	global xls_sn "${path}/03_Tool/GMB_Sim_tool_II.xlsx"
	
	
	
	global xls_out    	"${path}/03_Tool/GMB_Sim_tool_II.xlsx"
	
	global data_sn 		"${path}/01_data/1_raw/${country}"    
	global presim       "${path}/01_data/2_pre_sim/${country}"
	global tempsim      "${path}/01_data/3_temp_sim"
	global data_out    	"${path}/01_data/4_sim_output"

	global tool         "${path}/03_Tool" 
	
	global theado       "$thedo/ado"
	global thedo_pre    "$thedo/_pre_sim/${country}"
	
	scalar t1 = c(current_time)
	
// Global about the type of simulation.
global devmode = 1  			// Indicates if we run a developers mode of the tool.
								// In the developers mode all the data is being saved 
								// in .dta files in the subfolders in 3_temp_sim 
global asserts_ref2018 = 0

global save_scenario = 1
global save_dtas = 1
*global scenario_name_save = "Ref_2019"
global load_scenario = 0
global delete_scenario = 0


							
*===============================================================================
// Run necessary ado files
*===============================================================================

local files : dir "$theado" files "*.ado"
foreach f of local files{
	 qui: cap run "$theado//`f'"
}


*===============================================================================
// Run pre_simulation files (Only run once)
*===============================================================================

	*******************************************************************
	*******************************************************************
	//-Creating the other necessary variables to run do-files 10 & 11. // 
	
	use  "$presim/01_menages.dta", replace 
 
	keep hhid
 
	// 02. Income Taxes
	preserve
		 foreach var in income_tax income_tax_reduc trimf {
			gen `var'=0
		 } 
		 save "$tempsim/income_tax_collapse.dta", replace
	restore
	
	// 03. Social security contribution
	preserve
		 foreach var in csh_css csp_fnr csp_ipr csh_ipm {
			gen `var'=0
		 } 
		 save "$tempsim/social_security_contribs.dta", replace
	restore
	
	/*
	// 04. Direct Transfers
	preserve
		 foreach var in am_BNSF am_subCMU am_subCMU100 am_subCMU50 am_CMU am_sesame am_moin5 am_cesarienne am_Cantine am_bourse csh_mutsan {
			gen `var'=0
		 } 
		 save "$tempsim/Direct_transfers.dta", replace
	restore
	
	*/

	// 06. subsidies
	preserve
		foreach var in subsidy_elec_direct subsidy_elec_indirect subsidy_fuel_direct subsidy_fuel_indirect subsidy_eau_direct subsidy_eau_indirect subsidy_agric{
			gen `var'=0
		}
		save "${tempsim}/Subsidies" , replace 
	restore
    
	// 07. Excise taxes
	preserve
		foreach var in excise_taxes{
			gen `var'=0
		}
		save "${tempsim}/Excise_taxes" , replace 
	restore
    
	
	// 00. Verylong data according to the policy
	// 06. subsidies
	if ($run_excises == 1) {
		
		use "$presim/05_netteddown_expenses_SY.dta", clear
					
		foreach var in achats_sans_subs achats_sans_subs_dir achats_net {
			cap gen `var'=0
		}

		replace achats_sans_subs = achats_net_excise

		save "$tempsim/Subsidies_verylong.dta", replace 	
	}
	
	// 07. Excise taxes
	use "$presim/05_netteddown_expenses_SY.dta", clear
			
	foreach var in achats_avec_excises achats_sans_subs achats_sans_subs_dir achats_net {
		cap gen `var'=0
	}

	replace achats_avec_excises = achats_net_VAT
	
	save "$tempsim/Excises_verylong.dta", replace 

	

*******************************************************************
//-Run do-files to the VAT simulation. // 
	
*-------------------------------------
// 1. Pull Macros
*-------------------------------------

 include  "$thedo/01. Pullglobals.do"



*-------------------------------------
// 2. Direct Tax - PIT
*------------------------------------- 
 
qui: include "$thedo/02. Income Tax.do" 
 

*-------------------------------------
// 2. Direct Tax - PIT
*-------------------------------------  

qui: include "$thedo/03. SocialSecurityContributions.do"  
 
 
*-------------------------------------
// 4. Direct Transfers
*-------------------------------------
 qui: include "$thedo/04. Direct GMB_Madi.do"
 
 
 
	// 04. Direct Transfers
	preserve
	 use "$tempsim/Direct_transfers.dta", clear 
		 foreach var in am_subCMU am_subCMU100 am_subCMU50 am_CMU am_sesame am_moin5 am_cesarienne  csh_mutsan {
			cap gen `var'=0
			replace `var' = 0 // just to run senegal
		 } 
		 save "$tempsim/Direct_transfers.dta", replace
	restore
 
*-------------------------------------
// 13. Customs Duties
*-------------------------------------
qui: include "$thedo/05. Custom_duties.do" 

*-------------------------------------
// 6. Subsidies
*-------------------------------------

qui: include "$thedo/06. Subsidies.do"

*-------------------------------------
// 7. Excises
*-------------------------------------

if ($run_excises == 1) qui: include "$thedo/07. Excise_taxes.do"

*-------------------------------------
// 8. VAT
*-------------------------------------

qui: include "$thedo/08. Value Added Tax.do"


*-------------------------------------
// 9. In-kind Transfers
*-------------------------------------

 qui: include "$thedo/09. Inkind_GMB.do"
 
*-------------------------------------
// 10. Final income aggregation
*-------------------------------------

qui: include "$thedo/10. Income_Aggregate_cons_based.do"

*-------------------------------------
// 11. Process outputs
*-------------------------------------
 

qui: include "$thedo/11. Output_scenarios.do"

if "`sce_debug'"=="yes" dis as error  "You have not turned off the debugging phase in ind tax dofile !!!"

*===============================================================================
// Launch Excel
*===============================================================================

shell ! "$xls_out"

scalar t2 = c(current_time)
display "Running the complete tool took " (clock(t2, "hms") - clock(t1, "hms")) / 1000 " seconds"




	
	
	
	
	
	