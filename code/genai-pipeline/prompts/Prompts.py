prompt_obj = {
    "BasicInformation": {
        "Seccion1" : "Generate a detailed JSON object titled 'Biomass' that encapsulates comprehensive data on "
                     "lesser-known yet promising biomass sources from Latin America and the Caribbean. Specifically, "
                     "include information on species, common names, the raw organic materials utilized, and the primary "
                     "countries of production. These biomass sources should be those that have shown potential in "
                     "laboratory or pilot scale experiments for market applications but are not yet widely adopted "
                     "industrially. Ensure to provide references to relevant scientific studies, technical reports, or "
                     "market analyses that support the data. This information should be meticulously organized in a "
                     " JSON object format within the JSON object with fields: species, common_name, raw_organic_material "
                     ", and main_country.",
        # "Seccion1" : "Generate a detailed JSON object titled 'Biomass' that encapsulates comprehensive data on"
        #              "lesser-known yet promising biomass sources from Latin America and the Caribbean. Specifically,"
        #              "include information on this specie Saccharum officinarum, common names, the raw organic materials utilized, and the primary"
        #              "countries of production. These biomass sources should be those that have shown potential in"
        #              "laboratory or pilot scale experiments for market applications but are not yet widely adopted"
        #              "industrially. Ensure to provide references to relevant scientific studies, technical reports, or"
        #              "market analyses that support the data. This information should be meticulously organized in a"
        #              "table format within the JSON object with fields: species, common_name, raw_organic_material, and"
        #              "main_country.",
        "Seccion2" : "Please provide a detailed JSON object for a given species: %s. This JSON should include the"
                     "following data attributes: 'description' detailing the biological and physical characteristics of"
                     "the species, 'known_use' listing validated and laboratory or pilot-scale tested applications that"
                     "have not yet been adopted by industry, 'negative_impact' outlining any potential adverse effects"
                     "on the environment or other sectors, and 'source_class' and 'source_subclass'. This information"
                     "should be based on scientific research and insights into innovative biomass sources with potential"
                     "market applications. Ensure the JSON object's principal node name is '%s'.",
        "Seccion3" : "Please provide detailed information for the given species: %s, focusing on its Biomass Class,"
                     "Source Type, and the Technology Readiness Level (TRL) necessary for high-value transformation of"
                     "this biomass. Exclude traditional uses unless these involve modern technological enhancements."
                     "Present this data in a JSON format with the primary node named '%s' and attributes including"
                     "'biomass_class', 'source_type', and 'trl_eu'. Include references to relevant scientific studies or"
                     "technical reports documenting these processes."
    },
    "TransformationProcess": {
        "Seccion1": "Given the specific species biomass: %s, and %s trl, provide a concise description of the transformation"
                    "process including its respective academic references. What are the end products of this"
                    "transformation? Present all information in APA format 7th edition. Structure this response as a"
                    "JSON object with the principal node name '%s'. Include the following data attributes:"
                    "'description_trans_process', 'evidence_references', 'resulting_products', and 'references_section'.",
        "Seccion2" : "Given %s from the processing of given  specific biomasss: %s, please provide their potential"
                     "industrial applications, and identify any contaminants that could affect their transformation"
                     "processes or final results. Include respective references formatted in APA 7th edition. Present"
                     "this information in a JSON object with the principal node named '%s', and include data attributes"
                     "for industrial applications ('industrial_app'), potential contaminants ('contaminants'), and a"
                     "section for references ('references_section').",
        "Seccion3" : "From this industrial application: %s concerning the %s of the given biomass,"
                     "is there unrestricted access to intellectual property? Are there any patents related to this"
                     "process, or has it been licensed to any third party? Please respond with 'yes', 'no', or 'unsure'."
                     "Also, include the appropriate references formatted in APA style (7th edition). Present your"
                     "response as a JSON object with the principal node named '%s' and include data attributes for "
                     "'access_inte_prop' (indicating free access to intellectual property), 'patents' (indicating "
                     "existence of patents), 'licenced3rd' (indicating if the process has been licensed to third"
                     "parties), and 'references_section' (for listing the references)."
    },
    "Scalability": {
        "Seccion1" : "Investigate the technical scalability of processing %s derived from the given biomass species."
                     "Determine if product or service is scalable and identify possible challenges associated with"
                     "scaling up. Additionally, detail the necessary equipment, supplies, and skills required for"
                     "effective scaling. Present the findings in a JSON format with the principal node named '%s'. Each "
                     "species should have data attributes including 'technical_scalability' (options: Yes, Not Yet), "
                     "'technical_scalability_challenges', 'req_equipment', 'req_supplies', 'req_skills', and a section "
                     "for references formatted according to APA 7th edition. Label this section as 'references_section'.",
        "Seccion2" : "Considering the given biomass %s and the %s or service derived from the specified %s, what are the"
                     "minimum and maximum scalable production levels? Provide the corresponding references in APA format,"
                     "7th edition. Additionally, present this information in a JSON object with the main node named '%s'"
                     "and the attributes of data 'min_scale_prod', 'max_scale_prod', and 'references_section'. ",
        "Seccion3" : "To evaluate the logistical feasibility and scalability of %s derived from processing biomass %s"
                     "using this service/product, address the following: 1. Is the logistical scalability of these"
                     "products feasible? (Yes, Not Yet). 2. If the answer is 'Yes', what are the associated logistical"
                     "challenges? 3. If the answer is 'Not Yet', specify the main barriers, gaps, and potential solutions."
                     "Provide the responses in a JSON object with the main node named '%s', and data attributes "
                     "`logistical_feasibility`, `logistical_challenges`, and `references_section` with relevant"
                     "references in APA format, 7th edition.",
        "Seccion4" : "Considering the given biomass %s and the %s or service derived from the specified %s for potential"
                     "products or services, investigate the economic scalability. Address the following: 1. Is the "
                     "economic scalability of these products feasible? (Yes, Not Yet). 2. If the answer is 'Yes', what "
                     "are the associated economical challenges? 3. If the answer is 'Not Yet', specify the main barriers,"
                     "gaps, and potential solutions. Please analyze various economic aspects including processing costs,"
                     "main cost drivers, and prices of both main and complementary raw materials. Provide your findings"
                     "in a JSON object with the principal node named '%s'. The data attributes should include "
                     "'economic_scalability', 'economic_challenges', and 'references_section', with all references"
                     "formatted according to APA 7th edition.",
        "Seccion5" : "For the given biomass %s provide the necessary information about the biomass required for this %s."
                     "Specifically, detail the Annual Availability (specifying what months the biomass is available or "
                     "being produced) and the climate or biome optimal for each species. Present this information in a "
                     "JSON object with the principal node name '%s'. Include data attributes for each species detailing"
                     "'annual_availability' and 'climate_biome', and include a 'references_section' for sourcing"
                     "information."
    },
    "SustainableDevelopment": {
        "Seccion1" : "With the given %s, does the %s contribute to or could it potentially contribute to the"
                     "preservation or revalorization of the %s? Additionally, assess if this transformation could"
                     "support the principles of the circular economy. Please provide your analysis in a JSON object with"
                     "the principal node named '%s'. The data attributes should include 'contribution_preservation' "
                     "(detailing how the process aids in species preservation or revalorization), 'contribution_economy'"
                     "(explaining the impact on the circular economy), and 'references_section' (citing relevant sources "
                     "and studies).",
        "Seccion2" : "Considering the %s of the given %s, does this transformation contribute to any Sustainable"
                     "Development Goals (SDGs)? Additionally, does it help to close circularity gaps, replace materials"
                     "derived from fossil fuels, and reduce the impact of greenhouse gases? Please provide these insights"
                     "in a JSON object format with the principal node named '%s'. The data attributes should include"
                     "sdg_contribution, circular_gap, greenhouse_gases_eff, and references_section."
    },
    "MarketPotential": {
        "Seccion1" : "Process: %s for the given biomass %s, calculate the production costs and estimate the economic"
                     "value per unit. What unit is used for these estimations? Provide a detailed explanation of the"
                     "transformation process to reach this value, including any unit conversions. Format all data within"
                     "a JSON object with the principal node name '%s'. The JSON object should include data attributes: "
                     "value_unit, economic_val_est, and references_section, formatted according to APA format 7th edition.",
        "Seccion2" : "Given the %s derived from the processing of the biomass %s, please provide a detailed structure"
                     "cost analysis and a market summary analysis for this specific product. Ensure the use of real,"
                     "up-to-date data, clearly stating the date of each data source used. Present the findings in a JSON"
                     "object format with the principal node name: '%s'. The data attributes should include"
                     "'structure_cost_analysis', 'market_summary_analysis', and 'references_section'. Each reference"
                     "should be formatted according to APA format 7th edition. Additionally, include similar cost"
                     "breakdown and market analysis data for rice and corn biomass products within the same JSON"
                     "structure, ensuring all information is current and properly sourced.",
        "Seccion3" : "Considering the %s, identify the leading company within the industry that engages in similar"
                     "activities. Additionally, list potential donors and financing institutions that could support such"
                     "transformations in Latin America and the Caribbean. Present the information in a JSON object with"
                     "the principal node named '%s'. The data attributes should include 'best_company', 'potential_donors',"
                     "and 'references_section'. Ensure all references are formatted according to the APA 7th edition "
                     "guidelines. Include insights on the broader context of biomass processing in the region."
    },
    "OtherConsiderations": {
        "Seccion1" : "For the %s derived from the given biomass %s, what role would local and indigenous"
                     "communities play in the production of this biomass? Would permits be required to access these"
                     "biological and genetic resources to develop such a transformation in Latin America and the"
                     "Caribbean, or to use this biomass derived from these regions? Describe the involvement of"
                     "indigenous communities and the permit requirements for the biomass collection in Latin America in"
                     "a JSON object. Include examples of real communities in Latin America and the Caribbean that are"
                     "directly affected or benefited. Provide this response in a JSON object with the main node named"
                     "'%s', and data attributes 'indigenous_comm', 'biological_resources', and 'references_section', "
                     "ensuring that relevant references are included in APA 7th edition format.",
        "Seccion2" : "For the production of the given %s in Latin America and the Caribbean, what are the applicable"
                     "regulations, certifications, quality risks, and waste management practices? Provide references in"
                     "APA format, 7th edition. Present this response in a JSON object with the main node named '%s', and"
                     "data attributes for 'regulations', 'certifications', 'quality_risks', 'waste_management', and 'references_section'."
    }
}

req_prompt = {
    "BasicInformation": {
            "Seccion2" : ["species", "species"],
            "Seccion3" : ["species", "species"]
    },
    "TransformationProcess": {
        "Seccion1" : ["species", "trl_eu", "species"],
        "Seccion2" : ["resulting_products", "species", "species"],
        "Seccion3" : ["industrial_app", "description_trans_process","species"]
    },
    "Scalability": {
        "Seccion1" : ["resulting_products", "species"],
        "Seccion2" : ["species", "resulting_products", "description_trans_process", "species"],
        "Seccion3" : ["resulting_products", "species", "species"],
        "Seccion4" : ["species", "resulting_products", "description_trans_process", "species"],
        "Seccion5" : ["species", "description_trans_process", "species"]
    },
    "SustainableDevelopment": {
            "Seccion1" : ["industrial_app", "description_trans_process", "species", "species"],
            "Seccion2" : ["industrial_app", "description_trans_process", "species"]
    },
    "MarketPotential": {
        "Seccion1" : ["description_trans_process", "species", "species"],
        "Seccion2" : ["resulting_products", "species", "species"],
        "Seccion3" : ["resulting_products", "species"]
    },
    "OtherConsiderations": {
        "Seccion1" : ["resulting_products", "species", "species"],
        "Seccion2" : ["resulting_products", "species"]
    },
}

categorical_data = {
    "Biomass Class": {
        "Natural Biomass": 'N',
        "Residual Biomass": 'R',
        "Produced Biomass": 'P'
    },
    "Source Type": {
        "Agricultural crops": 1,
        "Agricultural residues": 2,
        "Animal residues": 3,
        "Animals": 4,
        "Forestry crops": 5,
        "Forestry residues": 6,
        "Industrial residues": 7,
        "Marine": 8,
        "Microorganism": 9,
        "Municipal solid waste": 10,
        "Plants": 11,
        "Sewage": 12
    },
    "Source Class": {
        "Animal or vegetable fats and oils and their cleavage products; prepared animal fats; animal or vegetable waxes": 1,
        "Animal originated products; not elsewhere specified or included": 2,
        "Animals; live": 3,
        "Articles of leather; saddlery and harness; travel goods, handbags and similar containers; articles of animal gut (other than silk-worm gut)": 4,
        "Beverages, spirits and vinegar": 5,
        "Cereals": 6,
        "Cocoa and cocoa preparations": 7,
        "Coffee, tea, mate and spices": 8,
        "Cork and articles of cork": 9,
        "Cotton": 10,
        "Dairy produce; birds' eggs; natural honey; edible products of animal origin, not elsewhere specified or included": 11,
        "Fish and crustaceans, molluscs and other aquatic invertebrates": 12,
        "Food industries, residues and wastes thereof; prepared animal fodder": 13
    },
    "Source Subclass": {
        "Algae": 1,
        "Archae": 2,
        "Bacteria": 3,
        "Beef cattle": 4,
        "Bees": 5,
        "Bryophyta": 6,
        "Camelids": 7,
        "Corals reefs": 8,
        "Cotton seed": 9,
        "Cotton straw": 10,
        "Crop weeds": 11,
        "Crustose lichens": 12,
        "Dairy cattle": 13,
        "Eukayriotica algae": 14,
        "Ferns": 15,
        "Fishes": 16,
        "Foliose lichens": 17,
        "Forage crops": 18,
        "Fruit": 19,
        "Fruticose lichens": 20,
        "Fungi": 21,
        "Goats": 22,
        "Grains": 23,
        "Grapes and wine": 24
    },
    "Technology Readiness Level (TRL-EU)": {
        "TRL5: Technology validated in relevant environment": 1,
        "TRL6: Technology demonstrated in relevant environment": 2,
        "TRL7: System model or prototype demonstration in operational environment": 3,
        "TRL8: System/model produced and qualified": 4,
        "TRL9: Actual system proven in operational environment": 5
    },
    "Intellectual Property": [
        "Yes",
        "No",
        "Unsure"
    ],
    "Patents associated": [
        "Yes",
        "No",
        "Unsure"
    ],
    "Patent been licensed": [
        "Yes",
        "No",
        "Unsure"
    ],
    "Climate or Biome": [
        "Bare soil biome",
        "Boreal Forest biome",
        "Cropland biome",
        "Desert biome",
        "Glacier biome",
        "Grassland biome",
        "Natural wetland biome",
        "Polar",
        "Savanna biome",
        "Shrub biome",
        "Temperate Broadleaf Forest biome",
        "Temperate Coniferous forest biome",
        "Tropical/Subtropical Forest biome",
        "Tundra biome",
        "Unknown"
    ],
    "Sustainable Development Goals": [
        "Affordable and clean energy",
        "Clean water and sanitation",
        "Climate Action",
        "Decent work and economic growth",
        "Gender equality",
        "Good health and well-being",
        "Industry, innovation and infrastructure",
        "Life Below Water",
        "Life On Land",
        "No poverty",
        "Partnerships for the goals",
        "Peace, justice and strong institutions",
        "Quality education",
        "Reduced Inequalities",
        "Responsible Consumption and Production",
        "Sustainable Cities and Communities",
        "Zero hunger"
    ],
    "Location": {
    "Afghanistan": 1,
    "Åland Islands": 2,
    "Albania": 3,
    "Algeria": 4,
    "American Samoa": 5,
    "Andorra": 6,
    "Angola": 7,
    "Anguilla": 8,
    "Antarctica": 9,
    "Antigua and Barbuda": 10,
    "Argentina": 11,
    "Armenia": 12,
    "Aruba": 13,
    "Australia": 14,
    "Austria": 15,
    "Azerbaijan": 16,
    "Bahamas": 17,
    "Bahrain": 18,
    "Bangladesh": 19,
    "Barbados": 20,
    "Belarus": 21,
    "Belgium": 22,
    "Belize": 23,
    "Benin": 24,
    "Bermuda": 25,
    "Bhutan": 26,
    "Bolivia": 27,
    "Bosnia and Herzegovina": 28,
    "Botswana": 29,
    "Bouvet Island": 30,
    "Brazil": 31,
    "British Indian Ocean Territory": 32,
    "British Virgin Islands": 33,
    "Brunei": 34,
    "Bulgaria": 35,
    "Burkina Faso": 36,
    "Burundi": 37,
    "Cambodia": 38,
    "Cameroon": 39,
    "Canada": 40,
    "Cape Verde": 41,
    "Caribbean Netherlands": 42,
    "Cayman Islands": 43,
    "Central African Republic": 44,
    "Chad": 45,
    "Chile": 46,
    "China": 47,
    "Christmas Island": 48,
    "Cocos (Keeling) Islands": 49,
    "Colombia": 50,
    "Comoros": 51,
    "Cook Islands": 52,
    "Costa Rica": 53,
    "Croatia": 54,
    "Cuba": 55,
    "Curaçao": 56,
    "Cyprus": 57,
    "Czechia": 58,
    "Denmark": 59,
    "Djibouti": 60,
    "Dominica": 61,
    "Dominican Republic": 62,
    "DR Congo": 63,
    "Ecuador": 64,
    "Egypt": 65,
    "El Salvador": 66,
    "Equatorial Guinea": 67,
    "Eritrea": 68,
    "Estonia": 69,
    "Eswatini": 70,
    "Ethiopia": 71,
    "Falkland Islands": 72,
    "Faroe Islands": 73,
    "Fiji": 74,
    "Finland": 75,
    "France": 76,
    "French Guiana": 77,
    "French Polynesia": 78,
    "French Southern and Antarctic Lands": 79,
    "Gabon": 80,
    "Gambia": 81,
    "Georgia": 82,
    "Germany": 83,
    "Ghana": 84,
    "Gibraltar": 85,
    "Greece": 86,
    "Greenland": 87,
    "Grenada": 88,
    "Guadeloupe": 89,
    "Guam": 90,
    "Guatemala": 91,
    "Guernsey": 92,
    "Guinea": 93,
    "Guinea-Bissau": 94,
    "Guyana": 95,
    "Haiti": 96,
    "Heard Island and McDonald Islands": 97,
    "Honduras": 98,
    "Hong Kong": 99,
    "Hungary": 100,
    "Iceland": 101,
    "India": 102,
    "Indonesia": 103,
    "Iran": 104,
    "Iraq": 105,
    "Ireland": 106,
    "Isle of Man": 107,
    "Israel": 108,
    "Italy": 109,
    "Ivory Coast": 110,
    "Jamaica": 111,
    "Japan": 112,
    "Jersey": 113,
    "Jordan": 114,
    "Kazakhstan": 115,
    "Kenya": 116,
    "Kiribati": 117,
    "Kosovo": 118,
    "Kuwait": 119,
    "Kyrgyzstan": 120,
    "Laos": 121,
    "Latvia": 122,
    "Lebanon": 123,
    "Lesotho": 124,
    "Liberia": 125,
    "Libya": 126,
    "Liechtenstein": 127,
    "Lithuania": 128,
    "Luxembourg": 129,
    "Macau": 130,
    "Madagascar": 131,
    "Malawi": 132,
    "Malaysia": 133,
    "Maldives": 134,
    "Mali": 135,
    "Malta": 136,
    "Marshall Islands": 137,
    "Martinique": 138,
    "Mauritania": 139,
    "Mauritius": 140,
    "Mayotte": 141,
    "Mexico": 142,
    "Micronesia": 143,
    "Moldova": 144,
    "Monaco": 145,
    "Mongolia": 146,
    "Montenegro": 147,
    "Montserrat": 148,
    "Morocco": 149,
    "Mozambique": 150,
    "Myanmar": 151,
    "Namibia": 152,
    "Nauru": 153,
    "Nepal": 154,
    "Netherlands": 155,
    "New Caledonia": 156,
    "New Zealand": 157,
    "Nicaragua": 158,
    "Niger": 159,
    "Nigeria": 160,
    "Niue": 161,
    "Norfolk Island": 162,
    "North Korea": 163,
    "North Macedonia": 164,
    "Northern Mariana Islands": 165,
    "Norway": 166,
    "Oman": 167,
    "Pakistan": 168,
    "Palau": 169,
    "Palestine": 170,
    "Panama": 171,
    "Papua New Guinea": 172,
    "Paraguay": 173,
    "Peru": 174,
    "Philippines": 175,
    "Pitcairn Islands": 176,
    "Poland": 177,
    "Portugal": 178,
    "Puerto Rico": 179,
    "Qatar": 180,
    "Republic of the Congo": 181,
    "Réunion": 182,
    "Romania": 183,
    "Russia": 184,
    "Rwanda": 185,
    "Saint Barthélemy": 186,
    "Saint Helena, Ascension and Tristan da Cunha": 187,
    "Saint Kitts and Nevis": 188,
    "Saint Lucia": 189,
    "Saint Martin": 190,
    "Saint Pierre and Miquelon": 191,
    "Saint Vincent and the Grenadines": 192,
    "Samoa": 193,
    "San Marino": 194,
    "São Tomé and Príncipe": 195,
    "Saudi Arabia": 196,
    "Senegal": 197,
    "Serbia": 198,
    "Seychelles": 199,
    "Sierra Leone": 200,
    "Singapore": 201,
    "Sint Maarten": 202,
    "Slovakia": 203,
    "Slovenia": 204,
    "Solomon Islands": 205,
    "Somalia": 206,
    "South Africa": 207,
    "South Georgia": 208,
    "South Korea": 209,
    "South Sudan": 210,
    "Spain": 211,
    "Sri Lanka": 212,
    "Sudan": 213,
    "Suriname": 214,
    "Svalbard and Jan Mayen": 215,
    "Sweden": 216,
    "Switzerland": 217,
    "Syria": 218,
    "Taiwan": 219,
    "Tajikistan": 220,
    "Tanzania": 221,
    "Thailand": 222,
    "Timor-Leste": 223,
    "Togo": 224,
    "Tokelau": 225,
    "Tonga": 226,
    "Trinidad and Tobago": 227,
    "Tunisia": 228,
    "Turkey": 229,
    "Turkmenistan": 230,
    "Turks and Caicos Islands": 231,
    "Tuvalu": 232,
    "Uganda": 233,
    "Ukraine": 234,
    "United Arab Emirates": 235,
    "United Kingdom": 236,
    "United States": 237,
    "United States Minor Outlying Islands": 238,
    "United States Virgin Islands": 239,
    "Uruguay": 240,
    "Uzbekistan": 241,
    "Vanuatu": 242,
    "Vatican City": 243,
    "Venezuela": 244,
    "Vietnam": 245,
    "Wallis and Futuna": 246,
    "Western Sahara": 247,
    "Yemen": 248,
    "Zambia": 249,
    "Zimbabwe": 250
  }
}