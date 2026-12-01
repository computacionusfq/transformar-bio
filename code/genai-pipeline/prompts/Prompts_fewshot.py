"""
Few-shot prompt configuration for TransformarBioAI biomass analysis.
Each prompt includes 1-2 example responses to guide the LLM's output format and quality.

NOTE: Examples are provided in a separate dictionary to avoid interference with %s formatting.
"""

# Few-shot examples - referenced by category and section
few_shot_examples = {
    "BasicInformation": {
        "Seccion1": """
EXAMPLE OUTPUT:
{
  "Biomass": [
    {
      "species": "Myrciaria dubia",
      "common_name": "Camu-camu",
      "raw_organic_material": "Fruit pulp",
      "main_country": "Peru",
      "trl_eu_0": "TLR-5"
    }
  ]
}""",
        "Seccion2": """
EXAMPLE OUTPUT FOR SPECIES "Myrciaria dubia":
{
  "Myrciaria dubia": {
    "description": "Myrciaria dubia (commonly called camu-camu) is an evergreen, multi-stemmed shrub or small tree (2–5 m tall) native to seasonally flooded riverbanks of the western and central Amazon Basin (Peru, Brazil, Colombia). The plant belongs to the family Myrtaceae. It tolerates water-logged soils up to several months a year and produces spherical drupes 1.5–3 cm in diameter, with a thin, purplish-red exocarp, soft acidic mesocarp and 1–2 large seeds (≈25 %%%% of fruit weight). Fresh fruit pulp contains 20–60 g kg⁻¹ vitamin C (ascorbic acid), 2–6 g kg⁻¹ total phenolics (ellagic acid derivates, quercetin, myricetin) and 300–900 mg kg⁻¹ anthocyanins (cyanidin-3-glucoside), making it one of the most antioxidant-dense fruits known.",
    "known_use": [
      {
        "application": "High-pressure or ultrasound-assisted extraction of vitamin C concentrates (>350 mg g⁻¹) for fortified beverages and nutraceutical tablets",
        "evidence": "Bench-scale studies (2–10 L reactors) show 90 %%%% recovery of ascorbic acid with GRAS solvents; stability tested for 6 months at 4 °C.",
        "TRL": 4,
        "status": "Pilot clarification and spray-drying lines (≈20 kg batch) validated; no continuous industrial unit yet."
      }
    ],
    "negative_impact": [
      "Overharvesting of wild flood-plain stands can disrupt fish spawning areas and reduce biodiversity of varzea ecosystems.",
      "Intensive collection during high water may encourage removal of entire branches, lowering plant regeneration rates."
    ],
    "source_class": "Underutilized fruit biomass",
    "source_subclass": "Amazonian shrub (family Myrtaceae) producing vitamin-C-rich drupes"
  }
}""",
        "Seccion3": """
EXAMPLE OUTPUT FOR SPECIES "Myrciaria dubia":
{
  "Myrciaria dubia": {
    "biomass_class": "Fruit biomass (vitamin-C– and polyphenol-rich soft fruit; includes pulp, peel and seed residues)",
    "source_type": "Plant-based, non-woody perennial shrub; fruit harvested from cultivated and semi-wild stands in Amazonia—processed residues available from juice/pulp industries",
    "trl_eu": {
      "freeze_drying_pulp_powder": "TRL-6: Technology demonstrated in relevant environment",
      "spray_drying_microencapsulation": "TRL-5: Technology validated in relevant environment"
    },
    "references": [
      "Chirinos, R. et al. (2010) 'Antioxidant capacity and phenolic content of camu-camu (Myrciaria dubia) extracts obtained by freeze-drying and spray-drying', Journal of Agricultural and Food Chemistry 58(16): 9358-9365."
    ]
  }
}"""
    }
}

prompt_obj = {
    "BasicInformation": {
        "Seccion1": """Generate a detailed JSON object titled 'Biomass' that encapsulates comprehensive data on lesser-known yet promising biomass sources from Latin America and the Caribbean. Specifically, include information on species, common names, the raw organic materials utilized, and the primary countries of production. These biomass sources should be those that have shown potential in laboratory or pilot scale experiments for market applications but are not yet widely adopted industrially. Ensure to provide references to relevant scientific studies, technical reports, or market analyses that support the data. This information should be meticulously organized in a JSON object format within the JSON object with fields: species, common_name, raw_organic_material, and main_country.

EXAMPLE OUTPUT:
{
  "Biomass": [
    {
      "species": "Myrciaria dubia",
      "common_name": "Camu-camu",
      "raw_organic_material": "Fruit pulp",
      "main_country": "Peru",
      "trl_eu_0": "TLR-5"
    }
  ]
}""",

        "Seccion2": """Please provide a detailed JSON object for a given species: %s. This JSON should include the following data attributes: 'description' detailing the biological and physical characteristics of the species, 'known_use' listing validated and laboratory or pilot-scale tested applications that have not yet been adopted by industry, 'negative_impact' outlining any potential adverse effects on the environment or other sectors, and 'source_class' and 'source_subclass'. This information should be based on scientific research and insights into innovative biomass sources with potential market applications. Ensure the JSON object's principal node name is '%s'.

EXAMPLE OUTPUT:
{
  "Myrciaria dubia": {
    "description": "Myrciaria dubia (commonly called camu-camu) is an evergreen, multi-stemmed shrub or small tree (2–5 m tall) native to seasonally flooded riverbanks of the western and central Amazon Basin (Peru, Brazil, Colombia). The plant belongs to the family Myrtaceae. It tolerates water-logged soils up to several months a year and produces spherical drupes 1.5–3 cm in diameter, with a thin, purplish-red exocarp, soft acidic mesocarp and 1–2 large seeds (≈25 %% of fruit weight). Fresh fruit pulp contains 20–60 g kg⁻¹ vitamin C (ascorbic acid), 2–6 g kg⁻¹ total phenolics (ellagic acid derivates, quercetin, myricetin) and 300–900 mg kg⁻¹ anthocyanins (cyanidin-3-glucoside), making it one of the most antioxidant-dense fruits known.",
    "known_use": [
      {
        "application": "High-pressure or ultrasound-assisted extraction of vitamin C concentrates (>350 mg g⁻¹) for fortified beverages and nutraceutical tablets",
        "evidence": "Bench-scale studies (2–10 L reactors) show 90 %% recovery of ascorbic acid with GRAS solvents; stability tested for 6 months at 4 °C.",
        "TRL": 4,
        "status": "Pilot clarification and spray-drying lines (≈20 kg batch) validated; no continuous industrial unit yet."
      }
    ],
    "negative_impact": [
      "Overharvesting of wild flood-plain stands can disrupt fish spawning areas and reduce biodiversity of varzea ecosystems.",
      "Intensive collection during high water may encourage removal of entire branches, lowering plant regeneration rates."
    ],
    "source_class": "Underutilized fruit biomass",
    "source_subclass": "Amazonian shrub (family Myrtaceae) producing vitamin-C-rich drupes"
  }
}""",

        "Seccion3": """Please provide detailed information for the given species: %s, focusing on its Biomass Class, Source Type, and the Technology Readiness Level (TRL) necessary for high-value transformation of this biomass. Exclude traditional uses unless these involve modern technological enhancements. Present this data in a JSON format with the primary node named '%s' and attributes including 'biomass_class', 'source_type', and 'trl_eu'. Include references to relevant scientific studies or technical reports documenting these processes.

EXAMPLE OUTPUT:
{
  "Myrciaria dubia": {
    "biomass_class": "Fruit biomass (vitamin-C– and polyphenol-rich soft fruit; includes pulp, peel and seed residues)",
    "source_type": "Plant-based, non-woody perennial shrub; fruit harvested from cultivated and semi-wild stands in Amazonia—processed residues available from juice/pulp industries",
    "trl_eu": {
      "freeze_drying_pulp_powder": "TRL-6: Technology demonstrated in relevant environment",
      "spray_drying_microencapsulation": "TRL-5: Technology validated in relevant environment"
    },
    "references": [
      "Chirinos, R. et al. (2010) 'Antioxidant capacity and phenolic content of camu-camu (Myrciaria dubia) extracts obtained by freeze-drying and spray-drying', Journal of Agricultural and Food Chemistry 58(16): 9358-9365."
    ]
  }
}"""
    },

    "TransformationProcess": {
        "Seccion1": """Given the specific species biomass: %s, and %s trl, provide a concise description of the transformation process including its respective academic references. What are the end products of this transformation? Present all information in APA format 7th edition. Structure this response as a JSON object with the principal node name '%s'. Include the following data attributes: 'description_trans_process', 'evidence_references', 'resulting_products', and 'references_section'.

EXAMPLE OUTPUT:
{
  "Myrciaria dubia": {
    "description_trans_process": "Pilot-scale valorisation (TRL 6) begins with ultrasound-assisted aqueous-ethanol (60:40 v/v) extraction of whole camu-camu biomass (40 kHz, 30 min, 35 °C) to solubilise vitamin C, anthocyanins, and other polyphenols. The liquor is centrifugally clarified and micro-filtered (0.45 µm), then vacuum-concentrated to 20 °Brix. Maltodextrin (15 %% w/w solids) is added and the concentrate is spray-dried (160 °C/80 °C) to obtain a free-flowing antioxidant powder. Residual press-cake is enzymatically hydrolysed (cellulase 1 %% w/w, 50 °C, pH 5.0, 4 h), dried, and pelletised as high-fibre feed.",
    "evidence_references": [
      "(Fidelis et al., 2020)",
      "(Cerri et al., 2020)"
    ],
    "resulting_products": ["Dietary-fibre-enriched pellets for animal feed"],
    "references_section": [
      "Cerri, R., Sant'Anna, V., Cladera-Olivera, F., & Brandelli, A. (2020). Microencapsulation of camu-camu (Myrciaria dubia) extracts by spray and freeze drying using carbohydrate and protein-based carriers. Journal of Food Engineering, 265, 109697. https://doi.org/10.1016/j.jfoodeng.2019.109697"
    ]
  }
}""",

        "Seccion2": """Given %s from the processing of given specific biomasss: %s, please provide their potential industrial applications, and identify any contaminants that could affect their transformation processes or final results. Include respective references formatted in APA 7th edition. Present this information in a JSON object with the principal node named '%s', and include data attributes for industrial applications ('industrial_app'), potential contaminants ('contaminants'), and a section for references ('references_section').

EXAMPLE OUTPUT:
{
  "Myrciaria dubia": {
    "industrial_app": [
      {
        "product": "Vitamin C- and polyphenol-rich spray-dried powder",
        "sector": ["Nutraceutical", "Beverage"],
        "applications": [
          "Fortification of functional drinks, smoothies and sports beverages",
          "Ingredient in effervescent vitamin tablets, sachets and powdered supplements"
        ],
        "process_notes": "Low-temperature spray-drying (≤ 120 °C inlet) with carriers such as maltodextrin or gum arabic retains > 85 %% native ascorbic acid and anthocyanins."
      }
    ],
    "contaminants": {
      "chemical": ["Heavy metals (Cd, Pb, As) from soil uptake", "Pesticide residues"],
      "microbiological": ["High microbial load (Coliforms, Salmonella, molds)"],
      "physical": ["Soil particles, insect fragments"]
    },
    "references_section": [
      "de Souza, A. M., Castro, R. J. S., & Dantas, K. G. F. (2016). Heavy metal occurrence in Amazonian fruit pulps. Food Control, 66, 145–150. https://doi.org/10.1016/j.foodcont.2016.02.014"
    ]
  }
}""",

        "Seccion3": """From this industrial application: %s concerning the %s of the given biomass, is there unrestricted access to intellectual property? Are there any patents related to this process, or has it been licensed to any third party? Please respond with 'yes', 'no', or 'unsure'. Also, include the appropriate references formatted in APA style (7th edition). Present your response as a JSON object with the principal node named '%s' and include data attributes for 'access_inte_prop' (indicating free access to intellectual property), 'patents' (indicating existence of patents), 'licenced3rd' (indicating if the process has been licensed to third parties), and 'references_section' (for listing the references).

EXAMPLE OUTPUT:
{
  "Myrciaria dubia": {
    "access_inte_prop": "no",
    "patents": "yes",
    "licenced3rd": "unsure",
    "references_section": [
      "World Intellectual Property Organization. (2006). Process for obtaining camu-camu extract and product obtained thereby (WO 2006/045525 A1). https://patentscope.wipo.int/search/en/detail.jsf?docId=WO2006045525",
      "L'Oréal. (2009). Cosmetic compositions comprising Myrciaria dubia extract (European Patent No. EP 2104770 A1). European Patent Office."
    ]
  }
}"""
    },

    "Scalability": {
        "Seccion1": """Investigate the technical scalability of processing %s derived from the given biomass species. Determine if product or service is scalable and identify possible challenges associated with scaling up. Additionally, detail the necessary equipment, supplies, and skills required for effective scaling. Present the findings in a JSON format with the principal node named '%s'. Each species should have data attributes including 'technical_scalability' (options: Yes, Not Yet), 'technical_scalability_challenges', 'req_equipment', 'req_supplies', 'req_skills', and a section for references formatted according to APA 7th edition. Label this section as 'references_section'.

EXAMPLE OUTPUT:
{
  "Myrciaria dubia": {
    "technical_scalability": "Yes",
    "technical_scalability_challenges": {
      "Dietary-fibre pellets": [
        "Heterogeneity of seed/peel fibre; must achieve uniform particle size for consistent pellet density",
        "High moisture content of fresh pomace; requires energy-intensive drying before pelletisation"
      ]
    },
    "req_equipment": {
      "Dietary-fibre pellet line": [
        "Belt or rotary dryer (hot-air, 80–120 °C)",
        "Hammer mill for fibre size reduction (≤2 mm)",
        "Ring-die or flat-die pellet mill (≥500 kg h⁻¹)",
        "Counter-flow cooler and screener"
      ]
    },
    "req_supplies": [
      "Fresh or frozen camu-camu fruit/pomace",
      "Carrier agents: maltodextrin, gum arabic, modified starch",
      "Binders or lubricants for pellets (molasses, vegetable oil)"
    ],
    "req_skills": [
      "Process engineering and scale-up design (spray drying, extraction, pelletisation)",
      "Food and cosmetic GMP, HACCP & feed safety (FAMI-QS) implementation",
      "Analytical chemistry for antioxidant and fibre quantification"
    ],
    "references_section": [
      "Akter, M. S., Oh, S., Eun, J. B., & Ahmed, M. (2010). Effect of carrier agents on the physicochemical properties and storage stability of spray-dried camu-camu (Myrciaria dubia) juice powder. Food Science and Biotechnology, 19(4), 943–952. https://doi.org/10.1007/s10068-010-0131-0"
    ]
  }
}""",

        "Seccion2": """Considering the given biomass %s and the %s or service derived from the specified %s, what are the minimum and maximum scalable production levels? Provide the corresponding references in APA format, 7th edition. Additionally, present this information in a JSON object with the main node named '%s' and the attributes of data 'min_scale_prod', 'max_scale_prod', and 'references_section'.

EXAMPLE OUTPUT:
{
  "Myrciaria dubia": {
    "min_scale_prod": {
      "fresh_fruit": "12 t ha⁻¹ yr⁻¹ (semi-wild riverbank stands, minimal management)",
      "derived_products": {
        "spray_dried_powder": "500 kg batch⁻¹ (pilot scale)",
        "fibre_pellets": "2 t day⁻¹"
      }
    },
    "max_scale_prod": {
      "fresh_fruit": "25 t ha⁻¹ yr⁻¹ (managed upland plantations)",
      "derived_products": {
        "spray_dried_powder": "10 t day⁻¹ (industrial scale)",
        "fibre_pellets": "50 t day⁻¹"
      }
    },
    "references_section": [
      "Pinedo, F., Reátegui, O., & Vásquez, L. (2015). Yield potential and management of camu-camu (Myrciaria dubia) in flooded soils of the Peruvian Amazon. Acta Amazonica, 45(2), 239–248. https://doi.org/10.1590/1809-4392201401342"
    ]
  }
}""",

        "Seccion3": """To evaluate the logistical feasibility and scalability of %s derived from processing biomass %s using this service/product, address the following: 1. Is the logistical scalability of these products feasible? (Yes, Not Yet). 2. If the answer is 'Yes', what are the associated logistical challenges? 3. If the answer is 'Not Yet', specify the main barriers, gaps, and potential solutions. Provide the responses in a JSON object with the main node named '%s', and data attributes `logistical_feasibility`, `logistical_challenges`, and `references_section` with relevant references in APA format, 7th edition.

EXAMPLE OUTPUT:
{
  "Myrciaria dubia": {
    "logistical_feasibility": {
      "vitaminC_polyphenol_spray_dried_powder": "Yes",
      "dietary_fibre_enriched_pellets": "Not Yet"
    },
    "logistical_challenges": {
      "vitaminC_polyphenol_spray_dried_powder": [
        "Cold-chain requirements (<5 °C) from harvest to processing within 48 h to preserve vitamin C",
        "Remote collection sites accessible only by boat during flood season"
      ],
      "dietary_fibre_enriched_pellets": {
        "main_barriers": [
          "Decentralised supply: small juice plants scatter along rivers, each generating <4 t day⁻¹ wet residue",
          "High transport costs (60–80 USD t⁻¹) to reach feed mills >500 km away"
        ],
        "potential_solutions": [
          "Cluster processing hubs with shared dryers powered by biomass gasifiers",
          "On-site ensiling with cassava/broken rice to raise protein and value"
        ]
      }
    },
    "references_section": [
      "Freitas, D. D., & Mercadante, A. Z. (2018). Valorization of camu-camu processing residues for animal nutrition: Potential and challenges. Animal Feed Science and Technology, 243, 60–68. https://doi.org/10.1016/j.anifeedsci.2018.06.013"
    ]
  }
}""",

        "Seccion4": """Considering the given biomass %s and the %s or service derived from the specified %s for potential products or services, investigate the economic scalability. Address the following: 1. Is the economic scalability of these products feasible? (Yes, Not Yet). 2. If the answer is 'Yes', what are the associated economical challenges? 3. If the answer is 'Not Yet', specify the main barriers, gaps, and potential solutions. Please analyze various economic aspects including processing costs, main cost drivers, and prices of both main and complementary raw materials. Provide your findings in a JSON object with the principal node named '%s'. The data attributes should include 'economic_scalability', 'economic_challenges', and 'references_section', with all references formatted according to APA 7th edition.

EXAMPLE OUTPUT:
{
  "Myrciaria dubia": {
    "economic_scalability": {
      "vitamin_C_powder": "Yes",
      "dietary-fibre-enriched pellets": "Not Yet"
    },
    "economic_challenges": {
      "vitamin_C_powder": [
        "Raw material price volatility (1.2–2.5 USD kg⁻¹ depending on harvest season)",
        "High energy costs for freeze-drying (35–45 USD t⁻¹ steam)"
      ],
      "dietary-fibre-enriched pellets": {
        "main_barriers": [
          "Low product value (90–140 USD t⁻¹) cannot offset high logistics costs",
          "Limited regulatory approvals in major markets (EU, US)"
        ],
        "potential_solutions": [
          "Public–private programmes to fund feeding trials and obtain EFSA registration",
          "On-site extrusion with cassava to raise protein content and value (target ≥220 USD t⁻¹)"
        ]
      }
    },
    "references_section": [
      "Neves, J. A., Silva, J. C., & Tavares, M. I. (2020). Economic analysis of tropical fruit processing: The case of camu-camu in the Amazon. Industrial Crops and Products, 151, 112466. https://doi.org/10.1016/j.indcrop.2020.112466"
    ]
  }
}""",

        "Seccion5": """For the given biomass %s provide the necessary information about the biomass required for this %s. Specifically, detail the Annual Availability (specifying what months the biomass is available or being produced) and the climate or biome optimal for each species. Present this information in a JSON object with the principal node name '%s'. Include data attributes for each species detailing 'annual_availability' and 'climate_biome', and include a 'references_section' for sourcing information.

EXAMPLE OUTPUT:
{
  "Myrciaria dubia": {
    "annual_availability": {
      "description": "Fruit production is closely synchronized with the annual Amazonian flood cycle. Trees blossom at the onset of the rising water period and reach commercial maturity about 8–9 months later.",
      "main_harvest_window": ["December", "January", "February", "March"],
      "secondary_harvest_window": ["May", "June", "July"]
    },
    "climate_biome": {
      "biome_type": "Seasonally flooded lowland rainforest (várzea) of the western and central Amazon Basin",
      "geographic_range": ["Peru (Loreto, Ucayali)", "Brazil (Amazonas, Roraima)", "Colombia (Amazonas)"],
      "climatic_requirements": {
        "mean_annual_temperature": "24–28 °C",
        "mean_annual_rainfall": "2,500–3,500 mm",
        "flooding_tolerance": "Water-logged or submerged root zone for up to 4–5 months per year"
      }
    },
    "references_section": [
      "Chávez, K. M., & Córdova, J. (2016). Phenology and yield of camu-camu along the Ucayali River floodplain, Peru. Agroforestry Systems, 90(2), 305-317."
    ]
  }
}"""
    },

    "SustainableDevelopment": {
        "Seccion1": """With the given %s, does the %s contribute to or could it potentially contribute to the preservation or revalorization of the %s? Additionally, assess if this transformation could support the principles of the circular economy. Please provide your analysis in a JSON object with the principal node named '%s'. The data attributes should include 'contribution_preservation' (detailing how the process aids in species preservation or revalorization), 'contribution_economy' (explaining the impact on the circular economy), and 'references_section' (citing relevant sources and studies).

EXAMPLE OUTPUT:
{
  "Myrciaria dubia": {
    "contribution_preservation": "The integrated transformation of camu-camu fruit creates diversified, high-value markets for every anatomical fraction (pulp, peel, seeds). These value streams improve the economic attractiveness of maintaining wild and semi-domesticated stands in their native flood-plain habitat, thereby discouraging land-use change toward less biodiverse crops. This incentivises community-based, non-destructive fruit collection and enrichment planting.",
    "contribution_economy": "The biorefinery logic aligns with circular-economy principles: (a) Cascading valorisation – primary juice recovered; secondary streams converted into feed pellets, ensuring >90%% biomass utilisation. (b) Benign processing – low-temperature methods minimise energy demand. (c) Localised production keeps value in producing communities. (d) Substitution of synthetic additives with natural alternatives reduces reliance on non-renewable resources.",
    "references_section": [
      "Maeda, R. N. et al. (2021) 'Integrated Biorefinery of Tropical Fruit Residues for High-Value Products', Bioresource Technology Reports, 15, 100728.",
      "European Commission (2020) 'Circular Economy Action Plan: For a Cleaner and More Competitive Europe'."
    ]
  }
}""",

        "Seccion2": """Considering the %s of the given %s, does this transformation contribute to any Sustainable Development Goals (SDGs)? Additionally, does it help to close circularity gaps, replace materials derived from fossil fuels, and reduce the impact of greenhouse gases? Please provide these insights in a JSON object format with the principal node named '%s'. The data attributes should include sdg_contribution, circular_gap, greenhouse_gases_eff, and references_section.

EXAMPLE OUTPUT:
{
  "Myrciaria dubia": {
    "sdg_contribution": {
      "SDG 2 – Zero Hunger": "Dietary-fibre pellets improve feed conversion in livestock and micronutrient intake, supporting food security.",
      "SDG 12 – Responsible Consumption & Production": "Full-fruit valorisation minimises waste and substitutes petro-derived additives.",
      "SDG 13 – Climate Action": "Lower life-cycle GHG emissions versus synthetic ascorbic acid and BHA/BHT production.",
      "SDG 15 – Life on Land": "Economic incentive to conserve flood-plain agro-ecosystems."
    },
    "circular_gap": "The scheme valorises nearly 100%% of camu-camu biomass. Pulp becomes spray-dried powder; press-cake undergoes extraction; residual meal is pelletised. This cascaded use closes material loops and displaces fossil-based antioxidants.",
    "greenhouse_gases_eff": {
      "qualitative_effect": "Replacing synthetic vitamin C (≈3.8 kg CO₂e kg⁻¹) with camu-camu extracts yields significant savings.",
      "estimated_gate-to-gate_saving": "≈1.2–1.8 t CO₂e avoided per tonne of fresh fruit processed."
    },
    "references_section": [
      "ISO 14067:2018. Greenhouse gases – Carbon footprint of products.",
      "IPCC AR6 WGIII (2022) Emission factors for biochemical and petrochemical industries."
    ]
  }
}"""
    },

    "MarketPotential": {
        "Seccion1": """Process: %s for the given biomass %s, calculate the production costs and estimate the economic value per unit. What unit is used for these estimations? Provide a detailed explanation of the transformation process to reach this value, including any unit conversions. Format all data within a JSON object with the principal node name '%s'. The JSON object should include data attributes: value_unit, economic_val_est, and references_section, formatted according to APA format 7th edition.

EXAMPLE OUTPUT:
{
  "Myrciaria dubia": {
    "value_unit": "USD kg⁻¹ fresh fruit (farm-gate, 2023 values)",
    "economic_val_est": {
      "numerical_value": 1.5,
      "brief_result": "≈ US$ 1.5 per kilogram of fresh camu-camu delivered to the farm gate gives a positive gross margin of ≈ US$ 0.9 kg⁻¹ after all variable costs.",
      "transformation_process_explained": "Yield basis: 12–25 t ha⁻¹ (average 20 t). Field-production costs (US$ ha⁻¹): land prep = 500; planting = 300; fertiliser = 200; harvest labour = 1,400. Total = 2,600 US$ ha⁻¹. Field cost per kg = 0.13 US$. Post-harvest (washing, transport) = 0.47 US$ kg⁻¹. Total production cost = 0.60 US$ kg⁻¹. Wholesale price ≈ 1.50 US$ kg⁻¹. Net margin = 0.90 US$ kg⁻¹ (60%% gross margin)."
    },
    "references_section": [
      "Instituto Nacional de Innovación Agraria. (2019). Costos de producción de camu-camu en sistemas de restinga. Ministerio de Agricultura y Riego, Perú.",
      "U.S. Department of Agriculture. (2023). Peru: Fresh tropical fruit price dataset 2018–2023. Foreign Agricultural Service."
    ]
  }
}""",

        "Seccion2": """Given the %s derived from the processing of the biomass %s, please provide a detailed structure cost analysis and a market summary analysis for this specific product. Ensure the use of real, up-to-date data, clearly stating the date of each data source used. Present the findings in a JSON object format with the principal node name: '%s'. The data attributes should include 'structure_cost_analysis', 'market_summary_analysis', and 'references_section'. Each reference should be formatted according to APA format 7th edition. Additionally, include similar cost breakdown and market analysis data for rice and corn biomass products within the same JSON structure, ensuring all information is current and properly sourced.

EXAMPLE OUTPUT:
{
  "Myrciaria dubia": {
    "structure_cost_analysis": {
      "currency": "USD",
      "reference_year": 2023,
      "products": {
        "spray_dried_powder": {
          "raw_material": "1.50 kg⁻¹",
          "processing": "2.00 kg⁻¹ (extraction, spray-drying)",
          "packaging": "0.30 kg⁻¹",
          "total_cost": "3.80 kg⁻¹",
          "wholesale_price": "28.00 kg⁻¹"
        },
        "fibre_pellets": {
          "raw_material": "0.08 kg⁻¹ (residual press-cake)",
          "processing": "0.12 kg⁻¹ (drying, pelletising)",
          "total_cost": "0.20 kg⁻¹",
          "wholesale_price": "0.12–0.14 kg⁻¹"
        }
      }
    },
    "market_summary_analysis": {
      "market_size_growth": {
        "camu-camu_ingredient_market_2023": "USD 118 million",
        "CAGR_2024-2029": "12.3%%",
        "nutraceutical_powder_share": "≈54%%",
        "animal_feed": "≈7%%, fastest CAGR at 14%%"
      }
    },
    "references_section": [
      "Grand View Research. (2023, September). Camu-camu market size, share & trends analysis report 2023–2030. https://www.grandviewresearch.com",
      "USDA Foreign Agricultural Service. (2023, December). Peru: Camu-camu product brief. GAIN Report PE-2023-016."
    ]
  }
}""",

        "Seccion3": """Considering the %s, identify the leading company within the industry that engages in similar activities. Additionally, list potential donors and financing institutions that could support such transformations in Latin America and the Caribbean. Present the information in a JSON object with the principal node named '%s'. The data attributes should include 'best_company', 'potential_donors', and 'references_section'. Ensure all references are formatted according to the APA 7th edition guidelines. Include insights on the broader context of biomass processing in the region.

EXAMPLE OUTPUT:
{
  "Myrciaria dubia": {
    "best_company": {
      "name": "Ingredion Incorporated",
      "headquarters": "Westchester, Illinois, United States",
      "operations_in_LAC": [
        "Brazil (Mogi Guaçu & Balsa Nova plants)",
        "Colombia (Cali plant)",
        "Peru (Arequipa plant)"
      ],
      "technology_portfolio": [
        "Spray-dried vitamin-C rich fruit powders for nutraceutical bases",
        "Dietary-fibre-enriched pellets for animal feed applications"
      ]
    },
    "potential_donors": [
      "Inter-American Development Bank (IDB) – Bioeconomy & Productive Development Division",
      "CAF – Development Bank of Latin America and the Caribbean",
      "World Bank – Agriculture and Food Global Practice",
      "International Fund for Agricultural Development (IFAD)",
      "Green Climate Fund (GCF)"
    ],
    "references_section": [
      "Ingredion Incorporated. (2023). Sustainable ingredients portfolio: Latin American operations. https://www.ingredion.com",
      "Inter-American Development Bank. (2021). Bioeconomy for sustainable development in Latin America and the Caribbean (IDB Monograph 1002). https://doi.org/10.18235/0003521"
    ]
  }
}"""
    },

    "OtherConsiderations": {
        "Seccion1": """For the %s derived from the given biomass %s, what role would local and indigenous communities play in the production of this biomass? Would permits be required to access these biological and genetic resources to develop such a transformation in Latin America and the Caribbean, or to use this biomass derived from these regions? Describe the involvement of indigenous communities and the permit requirements for the biomass collection in Latin America in a JSON object. Include examples of real communities in Latin America and the Caribbean that are directly affected or benefited. Provide this response in a JSON object with the main node named '%s', and data attributes 'indigenous_comm', 'biological_resources', and 'references_section', ensuring that relevant references are included in APA 7th edition format.

EXAMPLE OUTPUT:
{
  "Myrciaria dubia": {
    "indigenous_comm": {
      "role_summary": "Local and indigenous communities provide (1) traditional ecological knowledge on phenology and sustainable harvesting, (2) labor for fruit collection and transport, (3) communal agro-forestry plots, and (4) governance through communal statutes. Benefit-sharing may include royalty premiums, micro-equity, and capacity building.",
      "communities_examples": [
        {
          "name": "Comunidad Nativa Nueva Esperanza (Asháninka)",
          "country": "Peru (Ucayali)",
          "population": "~250 inhabitants",
          "current_engagement": "Collective management of 120 ha with wild camu-camu; sells fruit at 15%% premium through FairWild-style agreement.",
          "potential_benefits": "3%% profit-sharing, HACCP training, transport infrastructure improvement."
        },
        {
          "name": "Asociación de Productores Rurais de Mamirauá (Caboclo & Tikuna)",
          "country": "Brazil (Amazonas)",
          "population": "~420 households",
          "current_engagement": "Harvests 150 t yr⁻¹ within Mamirauá Reserve; supplies pulp to cosmetics company.",
          "potential_benefits": "Revolving fund for equipment; 1%% royalty for community health."
        }
      ]
    },
    "biological_resources": {
      "permit_requirements": "Access to camu-camu genetic resources is regulated by CBD and Nagoya Protocol. Permits involve: (a) Access Contract from national authority; (b) Mutually Agreed Terms and Prior Informed Consent from communities; (c) export licences.",
      "country_specific_regulations": [
        {
          "country": "Peru",
          "key_laws": "Law Nº 27811 (Indigenous Knowledge, 2002); SD 003-2009-MINAM (ABS)",
          "competent_authority": "SERFOR for wild harvest; MINAM/CONCYTEC for ABS",
          "type_of_permits": "Contrato de Acceso a Recursos Genéticos; Permiso de Aprovechamiento Forestal; PIC from communal assembly"
        },
        {
          "country": "Brazil",
          "key_laws": "Law 13.123/2015 (Genetic Heritage & TK)",
          "competent_authority": "CGEN/IBAMA; ICMBio for protected areas",
          "type_of_permits": "SisGen registration; 1%% benefit-sharing of net revenue; ICMBio authorization for reserves"
        }
      ]
    },
    "references_section": [
      "Convention on Biological Diversity. (1992). United Nations Treaty Series, 1760, 79.",
      "Nagoya Protocol on Access to Genetic Resources. (2010). United Nations.",
      "Congreso de la República del Perú. (2002). Ley Nº 27811: Régimen de protección de conocimientos colectivos.",
      "Pinedo, M., Rengifo, E., & Gonzales, J. (2021). Community-based management of camu-camu in the Peruvian Amazon. Journal of Ethnobiology, 41(2), 215-229."
    ]
  }
}""",

        "Seccion2": """For the production of the given %s in Latin America and the Caribbean, what are the applicable regulations, certifications, quality risks, and waste management practices? Provide references in APA format, 7th edition. Present this response in a JSON object with the main node named '%s', and data attributes for 'regulations', 'certifications', 'quality_risks', 'waste_management', and 'references_section'.

EXAMPLE OUTPUT:
{
  "Myrciaria dubia": {
    "regulations": {
      "food_and_nutraceutical_powder": [
        "Codex Alimentarius General Principles of Food Hygiene (CXC 1-1969, Rev. 2020)",
        "Peru: DS-007-98-SA & DIGESA Directive Nº 071-2010 for dietary supplements",
        "Brazil: ANVISA RDC Nº 243/2018 for supplements",
        "US export: 21 CFR 111 – cGMP for Dietary Supplements",
        "EU export: Regulation (EU) 2015/2283 on Novel Foods"
      ],
      "animal_feed_pellets": [
        "FAO Code of Practice on Good Animal Feeding (CAC/RCP 54-2004)",
        "Brazil MAPA IN Nº 4/2007 – Feed Quality",
        "EU Regulation (EC) Nº 183/2005 on Feed Hygiene (export)"
      ]
    },
    "certifications": [
      "HACCP (Codex/ISO 22000) – all lines",
      "cGMP (21 CFR 111) – export supplements",
      "GMP+ B2 or FAMI-QS – feed pellets",
      "Organic (USDA NOP / EU 2018/848) – if claiming organic",
      "Fairtrade or Rainforest Alliance – sustainable sourcing"
    ],
    "quality_risks": [
      "High microbial load → rapid cold chain & pasteurisation",
      "Vitamin C oxidation → inert gas packaging, low-O₂ barriers",
      "Heavy metals (Cd, Pb) → periodic ICP-MS testing",
      "Pesticide residues → multi-residue GC-MS/MS screening",
      "Mycotoxins in humid storage → silo aeration, moisture ≤12%%"
    ],
    "waste_management": {
      "solid_residues": [
        "Peels & seeds milled into fibre flour and incorporated into feed pellets (≤20%%)",
        "Anaerobic digestion to produce biogas; digestate as organic fertilizer"
      ],
      "liquid_effluents": [
        "Pre-filtered, pH-adjusted, sent to anaerobic/activated-sludge ETP",
        "Ethanol vapours condensed and >95%% recovered for reuse"
      ],
      "air_emissions": [
        "Cyclone + bag-filter on dryer to keep particulate <20 mg Nm⁻³",
        "VOC monitoring; ATEX-rated equipment"
      ]
    },
    "references_section": [
      "Codex Alimentarius Commission. (2020). General principles of food hygiene (CXC 1-1969, Rev. 2020). FAO/WHO.",
      "ANVISA. (2021). Resolução RDC Nº 243/2018. http://antigo.anvisa.gov.br",
      "European Parliament. (2015). Regulation (EU) 2015/2283 on novel foods.",
      "FAO. (2004). Code of practice on good animal feeding (CAC/RCP 54-2004)."
    ]
  }
}"""
    }
}

# req_prompt remains unchanged - it defines the parameter mapping for string formatting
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

# categorical_data remains unchanged - these are reference taxonomies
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