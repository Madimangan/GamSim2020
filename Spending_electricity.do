



// file paths 
		global xls_out		"${path}/03_Tool/_post_sim/Energy_subsidy_report.xlsx"
		global xls_sn    	"${path}/03_Tool/GMB_Sim_tool_V1_GMB.xlsx" 
		global numscenarios	4
		global coutryscen	"GMB GMB GMB GMB"	// Fill with the country of each simulation 
		*global proj_1		"Ref_2020_feb"
		global proj_1		"Ener_2024_mitg"
		global proj_2 		"Ener_2024_soc"
		global proj_3 		"Ener_2024_rev"
		global proj_4 		"Ener_2024_status"
		global proj_5		"Ener_2024_extr"
		global proj_6		"Ener_2024_connected"
		global proj_7		"Ener_2024_connect50"
		
		


	
		
		global policy		"subsidy_total subsidy_elec_direct subsidy_elec_indirect subsidy_fuel_direct subsidy_fuel_indirect subsidy_elec subsidy_fuel"
		
		global theado       "$thedo/ado"
		scalar t1 = c(current_time)


*===============================================================================
// Run necessary ado files
*===============================================================================

*cap run "$theado//costpush.ado"

*qui: include "$thedo/_post_sim/10.5. Electricity spending.do" 


// poverty and inequality 

		import excel "$xls_sn", sheet(allEner_2024_connect50) firstrow clear
		
		
		// total
		sum value if concat=="ymp_pc_fgt0_zref_ymp_."
		assert r(N)==1
		local pre = r(mean)
		sum value if concat=="ymp_inc_dirtransf_total_fgt0_zref_ymp_."
		assert r(N)==1
		local post = r(mean)
		local effect_1 = round(100*(`post'-`pre'),0.0001)
 // NAFA (Social transfers - BNSF for Senegal)
		sum value if concat=="ymp_inc_am_BNSF_fgt0_zref_ymp_."
		assert r(N)==1
		local post = r(mean)
		local effect_2 = round(100*(`post'-`pre'),0.0001)
 // Cantines
		sum value if concat=="ymp_inc_am_Cantine_fgt0_zref_ymp_."
		assert r(N)==1
		local post = r(mean)
		local effect_3 = round(100*(`post'-`pre'),0.0001) 
 // Scholarships for students in higher education
		sum value if concat=="ymp_inc_am_bourse_fgt0_zref_ymp_."
		assert r(N)==1
		local post = r(mean)
		local effect_4 = round(100*(`post'-`pre'),0.0001) 
 
 ** effect on inequality - GINI
 // total
		sum value if concat=="ymp_pc_gini__ymp_."
		assert r(N)==1
		local pre = r(mean)
		sum value if concat=="ymp_inc_dirtransf_total_gini__ymp_."
		assert r(N)==1
		local post = r(mean)
		local effect_5 = round(100*(`post'-`pre'),0.0001)

 
 // NAFA (Social transfers - BNSF for Senegal)
		sum value if concat=="ymp_inc_am_BNSF_gini__ymp_."
		assert r(N)==1
		local post = r(mean)
		local effect_6 = round(100*(`post'-`pre'),0.0001)  
 
 // Cantines
		sum value if concat=="ymp_inc_am_Cantine_gini__ymp_."
		assert r(N)==1
		local post = r(mean)
		local effect_7 = round(100*(`post'-`pre'),0.0001) 
 
 // Scholarships for students in higher education
        sum value if concat=="ymp_inc_am_bourse_gini__ymp_."
		assert r(N)==1
		local post = r(mean)
		local effect_8 = round(100*(`post'-`pre'),0.0001) 
		
		
 ** effect on Poverty Gap
 // total
		sum value if concat=="ymp_pc_fgt1_zref_ymp_."
		assert r(N)==1
		local pre = r(mean)
		sum value if concat=="ymp_inc_dirtransf_total_fgt1_zref_ymp_."
		assert r(N)==1
		local post = r(mean)
		local effect_9 = round(100*(`post'-`pre'),0.0001)
 
 // NAFA (Social transfers - BNSF for Senegal)
		sum value if concat=="ymp_inc_am_BNSF_fgt1_zref_ymp_."
		assert r(N)==1
		local post = r(mean)
		local effect_10 = round(100*(`post'-`pre'),0.0001)
 
 // Cantines
		sum value if concat=="ymp_inc_am_Cantine_fgt1_zref_ymp_."
		assert r(N)==1
		local post = r(mean)
		local effect_11 = round(100*(`post'-`pre'),0.0001) 
 
   
 
 // Scholarships for students in higher education
		sum value if concat=="ymp_inc_am_bourse_fgt1_zref_ymp_."
		assert r(N)==1
		local post = r(mean)
		local effect_12 = round(100*(`post'-`pre'),0.0001) 
 
 
 // Create a matrix with the locals created	
		clear 
		set obs 12
		gen mar =.
		forval n=1/12{
			replace mar = `effect_`n'' in `n'
		}
		
		
		 * export to excel 
		 global cell = "AA2"
		 export excel using "$xls_out", sheet("mar", modify) first(variable) cell($cell ) keepcellfmt 
		
		import excel "$xls_sn", sheet(allEner_2024_status) firstrow clear
		
		// total Ineqality
		sum value if concat=="ymp_pc_gini__ymp_."
		assert r(N)==1
		local pre = r(mean)
		sum value if concat=="ymp_inc_subsidy_total_gini__ymp_."
		assert r(N)==1
		local post = r(mean)
		local effect_1 = round(100*(`post'-`pre'),0.0001)
		
		sum value if concat=="ymp_pc_gini__ymp_."
		assert r(N)==1
		local pre = r(mean)
		sum value if concat=="ymp_inc_subsidy_fuel_gini__ymp_."
		assert r(N)==1
		local post = r(mean)
		local effect_2 = round(100*(`post'-`pre'),0.0001)
		
		sum value if concat=="ymp_pc_gini__ymp_."
		assert r(N)==1
		local pre = r(mean)
		sum value if concat=="ymp_inc_subsidy_elec_gini__ymp_."
		assert r(N)==1
		local post = r(mean)
		local effect_3 = round(100*(`post'-`pre'),0.0001)
		
		// Poverty
		sum value if concat=="ymp_pc_fgt0_zref_ymp_."
		assert r(N)==1
		local pre = r(mean)
		sum value if concat=="ymp_inc_subsidy_total_fgt0_zref_ymp_."
		assert r(N)==1
		local post = r(mean)
		local effect_4 = round(100*(`post'-`pre'),0.0001)
		
		sum value if concat=="ymp_pc_fgt0_zref_ymp_."
		assert r(N)==1
		local pre = r(mean)
		sum value if concat=="ymp_inc_subsidy_fuel_fgt0_zref_ymp_."
		assert r(N)==1
		local post = r(mean)
		local effect_5 = round(100*(`post'-`pre'),0.0001)
		
		sum value if concat=="ymp_pc_fgt0_zref_ymp_."
		assert r(N)==1
		local pre = r(mean)
		sum value if concat=="ymp_inc_subsidy_elec_fgt0_zref_ymp_."
		assert r(N)==1
		local post = r(mean)
		local effect_6 = round(100*(`post'-`pre'),0.0001)
		
		// Poverty gap
		sum value if concat=="ymp_pc_fgt1_zref_ymp_."
		assert r(N)==1
		local pre = r(mean)
		sum value if concat=="ymp_inc_subsidy_total_fgt1_zref_ymp_."
		assert r(N)==1
		local post = r(mean)
		local effect_7 = round(100*(`post'-`pre'),0.0001)
		
		sum value if concat=="ymp_pc_fgt1_zref_ymp_."
		assert r(N)==1
		local pre = r(mean)
		sum value if concat=="ymp_inc_subsidy_fuel_fgt1_zref_ymp_."
		assert r(N)==1
		local post = r(mean)
		local effect_8 = round(100*(`post'-`pre'),0.0001)
		
		sum value if concat=="ymp_pc_fgt1_zref_ymp_."
		assert r(N)==1
		local pre = r(mean)
		sum value if concat=="ymp_inc_subsidy_elec_fgt1_zref_ymp_."
		assert r(N)==1
		local post = r(mean)
		local effect_9 = round(100*(`post'-`pre'),0.0001)
		 
		 
		 
// create table 		 
		 clear 
		 set obs 9
		gen mar =.
		forval n=1/9{
			replace mar = `effect_`n'' in `n'
		}
		
		
		 * export to excel 
		 global cell = "T2"
		 export excel using "$xls_out", sheet("mar", modify) first(variable) cell($cell ) keepcellfmt 

	
	


// create the reference scenario 
preserve
		use "$tempsim/Elec_subsidies_direct_hhid_Ener_2024_statusref.dta", clear
		keep hhid spend_elec_bimonth
		rename spend_elec_bimonth spend_elec_bimonth_reference
		tempfile spending_Reference
		save `spending_Reference'
		save spending_Reference
restore
		
	forvalues scenario = 1/$numscenarios {
		
		use "$tempsim/Elec_subsidies_direct_hhid_${proj_`scenario'}.dta", clear

		
		
		foreach quantity in tranche1_tool tranche2_tool tranche3_tool tranche4_tool tranche5_tool tranche6_tool tranche7_tool{
			cap gen `quantity' = 0
}

* full tariffs 

		forval tranche = 1/7 {
			foreach group in PDPP PDMP PDGP WDPP WDMP {
				if "P${TariffT`tranche'_`group'}" == "P" {
					global TariffT`tranche'_`group' 0
				}
				dis " Tariff `tranche' `group' ${TariffT`tranche'_`group'}"
				if `tranche' <= $VATregime_elec {
					global pri`tranche'_`group' = ${TariffT`tranche'_`group'}*1.025
				}
				if `tranche' > $VATregime_elec {
					global pri`tranche'_`group' = ${TariffT`tranche'_`group'}*1.025*1.18
				}
			}
		}

		noi dis as error "For now I do it this way because it is marginal pricing, but when it is block, I would have to adjust it, or add the VAT details and all that."
cap drop spend_elec_bimonth
		gen     spend_elec_bimonth=872+tranche1_tool*$pri1_PDPP +tranche2_tool*$pri2_PDPP +tranche3_tool*$pri3_PDPP +tranche4_tool*$pri4_PDPP +tranche5_tool*$pri5_PDPP +tranche6_tool*$pri6_PDPP +tranche7_tool*$pri7_PDPP if prepaid_woyofal==0 & type_client==1  //postpaid DPP
		replace spend_elec_bimonth=872+tranche1_tool*$pri1_PDMP +tranche2_tool*$pri2_PDMP +tranche3_tool*$pri3_PDMP +tranche4_tool*$pri4_PDMP +tranche5_tool*$pri5_PDMP +tranche6_tool*$pri6_PDMP +tranche7_tool*$pri7_PDMP if prepaid_woyofal==0 & type_client==2  //postpaid DMP
		replace spend_elec_bimonth=872+869.21+tranche1_tool*$pri1_PDGP +tranche2_tool*$pri2_PDGP +tranche3_tool*$pri3_PDGP +tranche4_tool*$pri4_PDGP +tranche5_tool*$pri5_PDGP +tranche6_tool*$pri6_PDGP +tranche7_tool*$pri7_PDGP if prepaid_woyofal==0 & type_client==3  //postpaid DGP

		replace spend_elec_bimonth=858+tranche1_tool*$pri1_WDPP +tranche2_tool*$pri2_WDPP +tranche3_tool*$pri3_WDPP +tranche4_tool*$pri4_WDPP +tranche5_tool*$pri5_WDPP +tranche6_tool*$pri6_WDPP +tranche7_tool*$pri7_WDPP if prepaid_woyofal==1 & type_client==1  //prepaid DPP
		replace spend_elec_bimonth=858+tranche1_tool*$pri1_WDMP +tranche2_tool*$pri2_WDMP +tranche3_tool*$pri3_WDMP +tranche4_tool*$pri4_WDMP +tranche5_tool*$pri5_WDMP +tranche6_tool*$pri6_WDMP +tranche7_tool*$pri7_WDMP if prepaid_woyofal==1 & type_client==2  //prepaid DMP

merge 1:1 hhid using "$data_out/output_${proj_`scenario'}.dta", keepusing(yd_pc hhsize) nogen
		
	// run only if scenerio is mitigation. 	
			*replace spend_elec_bimonth = spend_elec_bimonth - am_rnu
			*replace spend_elec_bimonth = 0 if spend_elec_bimonth<0
		

		
	cap drop change_perc losers winners elec_percent energy_poor_5 connected 
		gen elec_percent = spend_elec_bimonth*6/(yd_pc*hhsize)
		recode elec_percent (.=0)
		cap gen energy_poor_5 = (elec_percent>0.05)
		cap gen connected = (spend_elec_bimonth!=.)

// identify winners and loosers		
		merge 1:1 hhid using `spending_Reference', nogen
		gen change_perc = (spend_elec_bimonth*100/spend_elec_bimonth_reference)-100
		recode change_perc (.=0)
		gen losers = (change_perc>=5)
		gen winners = (change_perc<=-5)
		
		save "$data_out/${proj_`scenario'}.dta", replace
	}
	
	
	forvalues scenario = 1/$numscenarios {
		
	}

	