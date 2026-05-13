

import excel "$xls_sn", sheet("TVA_raw_$country") firstrow clear
		ren  produit product_name
		drop if codpr==.
		
		recode elasticities (.=0)

* Clean product descriptions
gen prod_clean = lower(product_name)

* Remove punctuation for easier matching
replace prod_clean = subinstr(prod_clean, ".", "", .)
replace prod_clean = subinstr(prod_clean, ",", "", .)
replace prod_clean = subinstr(prod_clean, "(", "", .)
replace prod_clean = subinstr(prod_clean, ")", "", .)


gen coicop3 = .

* 011 Bread & cereals
replace coicop3 = 111 if ///
regexm(prod_clean, "bread|rice|flour|maize|spaghetti|cereal|millet|oat|couscous")

* 012 Meat
replace coicop3 = 112 if ///
regexm(prod_clean, "beef|chicken|meat|mutton|pork|goat|sheep|sausage")

* 013 Fish
replace coicop3 = 113 if ///
regexm(prod_clean, "fish|shrimp|oyster|sardine|tilapia|bonga|snapper")

* 014 Milk, cheese, eggs
replace coicop3 = 114 if ///
regexm(prod_clean, "milk|cheese|egg|yoghurt|butter")

* 015 Oils & fats
replace coicop3 = 115 if ///
regexm(prod_clean, "oil|margarine")

* 016 Fruits
replace coicop3 = 116 if ///
regexm(prod_clean, "apple|banana|orange|mango|fruit|pineapple|grape|lemon")

* 017 Vegetables
replace coicop3 = 117 if ///
regexm(prod_clean, "tomato|onion|pepper|cabbage|lettuce|okra|carrot")

* 018 Sugar, jam, honey
replace coicop3 = 118 if ///
regexm(prod_clean, "sugar|jam|honey|chocolate")

* 019 Other food
replace coicop3 = 119 if ///
regexm(prod_clean, "sauce|spice|ketchup|vinegar|salt")


* 021 Alcohol
replace coicop3 = 211 if ///
regexm(prod_clean, "beer|wine|whisky|brandy|champagne|guiness")

* 022 Tobacco
replace coicop3 = 212 if ///
regexm(prod_clean, "cigarette|tobacco|shisha|marlboro|benson|bond")


replace coicop3 = 311 if ///
regexm(prod_clean, "shirt|dress|jeans|trouser|skirt|underwear|tshirt|clothing")

replace coicop3 = 312 if ///
regexm(prod_clean, "shoe|sandals|boots|slippers|footwear")

replace coicop3 = 314 if ///
regexm(prod_clean, "laundry|dry cleaning|tailoring|sewing")



* Rent & housing
replace coicop3 = 401 if ///
regexm(prod_clean, "rent|housing")

* Maintenance/repair
replace coicop3 = 403 if ///
regexm(prod_clean, "plumbing|carpentry|painting|tiling|repair")

* Water & electricity
replace coicop3 = 404 if ///
regexm(prod_clean, "water|electricity")



replace coicop3 = 511 if ///
regexm(prod_clean, "bed|sofa|chair|table|wardrobe|furniture")

replace coicop3 = 512 if ///
regexm(prod_clean, "textile|curtain|carpet|blanket")

replace coicop3 = 531 if ///
regexm(prod_clean, "detergent|soap|cleaning|disinfectant")



replace coicop3 = 611 if ///
regexm(prod_clean, "medicine|medication|drug")

replace coicop3 = 622 if ///
regexm(prod_clean, "consultation|health service|procedure")


replace coicop3 = 711 if ///
regexm(prod_clean, "car|vehicle|motorcycle")

replace coicop3 = 722 if ///
regexm(prod_clean, "fuel|petrol|diesel")

replace coicop3 = 731 if ///
regexm(prod_clean, "bus|taxi|fare|transport|flight|ferry")


replace coicop3 = 831 if ///
regexm(prod_clean, "phone|call|internet|wifi|data")

replace coicop3 = 832 if ///
regexm(prod_clean, "post|parcel|delivery")

replace coicop3 = 1011 if ///
regexm(prod_clean, "school|tuition|education|exam|books")



replace coicop3 = 1111 if ///
regexm(prod_clean, "restaurant|sandwich|meal|dish|benachin")



replace coicop3 = 1211 if ///
regexm(prod_clean, "hair|barber|beauty|cosmetics|perfume")

replace coicop3 = 1251 if ///
regexm(prod_clean, "insurance")

replace coicop3 = 1261 if ///
regexm(prod_clean, "service|fees|charges")





* ANY food not yet classified → 119
replace coicop3 = 119 if missing(coicop3) & ///
regexm(prod_clean, "juice|drink|food|meal|dish|snack|soup|cream|powder")

* ANY services → 1261
replace coicop3 = 1261 if missing(coicop3) & ///
regexm(prod_clean, "service|fee|charges|payment|subscription|license")

* ANY repair → 1252
replace coicop3 = 1252 if missing(coicop3) & ///
regexm(prod_clean, "repair|installation|maintenance|fixing")

* ANY transport → 73X fallback
replace coicop3 = 731 if missing(coicop3) & ///
regexm(prod_clean, "transport|fare|ticket|travel")

* ANY household item → 532
replace coicop3 = 532 if missing(coicop3) & ///
regexm(prod_clean, "bucket|knife|plate|cup|spoon|pan|tool|utensil")




replace coicop3 = 119 if missing(coicop3) & regexm(prod_clean, "^other.*food|cereal|milk|meat|fish")

replace coicop3 = 711 if missing(coicop3) & regexm(prod_clean, "^other.*vehicle|transport")

replace coicop3 = 531 if missing(coicop3) & regexm(prod_clean, "^other.*cleaning|household")

replace coicop3 = 1211 if missing(coicop3) & regexm(prod_clean, "^other.*personal care")

replace coicop3 = 1261 if missing(coicop3) & regexm(prod_clean, "^other.*service|fees")





tab coicop3, missing

list product_name if missing(coicop3)


replace coicop3 = 212 if product_name == "Marlboro"
replace coicop3 = 211 if product_name == "Heineken"



gen coicop3_C = .

local keywords "rice beef fish beer repair service fee transport"

foreach k of local keywords {
    replace coicop3_C = 111 if missing(coicop3) & strpos(prod_clean, "`k'") > 0 & "`k'"=="rice"
    replace coicop3_C = 112 if missing(coicop3) & strpos(prod_clean, "`k'") > 0 & "`k'"=="beef"
    replace coicop3_C = 113 if missing(coicop3) & strpos(prod_clean, "`k'") > 0 & "`k'"=="fish"
    replace coicop3_C = 211 if missing(coicop3) & strpos(prod_clean, "`k'") > 0 & "`k'"=="beer"
    replace coicop3_C = 1252 if missing(coicop3) & strpos(prod_clean, "`k'") > 0 & "`k'"=="repair"
}

replace coicop3 = coicop3_C if coicop3==.


preserve 

use "$data_sn/all_purchase_coicop" , clear
keep item category code
duplicates drop code, force 
*collapse (mean) category, by(code)
ren code codpr
save "$data_sn/category", replace 

restore


merge 1:1 codpr using "$data_sn/category", nogen

keep category coicop product_name codpr

save "$presim/coicop3.dta", replace 



/*
preserve
keep if missing(coicop3)
contract prod_clean
sort -_freq
list in 1/50
restore
