from pydantic import BaseModel
from typing import Optional, Literal, List

class BIBaseSeccion1(BaseModel):
    species: str
    common_name: str
    raw_organic_material: str
    main_country: str

class BISeccion1(BaseModel):
    Biomass: List[BIBaseSeccion1]

class BISeccion2(BaseModel):
    description: str
    known_use: str
    negative_impact: str
    source_class: str
    source_subclass: str

class BISeccion3(BaseModel):
    biomass_class: str
    source_type: str
    trl_eu: str

class TPSeccion1(BaseModel):
    description_trans_process: str
    trans_process: str
    resulting_products: str

class TPSeccion2(BaseModel):
    industrial_app: str
    contaminants: str

class TPSeccion3(BaseModel):
    access_inte_prop: str
    patents: str
    licenced3rd: str

class ScaSeccion1(BaseModel):
    technical_scalability: str
    technical_scalability_challenges: str
    req_equipment: str
    req_supplies: str
    req_skills: str

class ScaSeccion2(BaseModel):
    min_scale_prod: str
    max_scale_prod: str

class ScaSeccion3(BaseModel):
    logistical_stability: str
    logistical_challenges: str

class ScaSeccion4(BaseModel):
    economic_stability: str
    economic_challenges: str

class ScaSeccion5(BaseModel):
    annual_Availability: str
    climate_biome: str

class SDSeccion1(BaseModel):
    contribution_preservation: str
    contribution_economy: str

class SDSeccion2(BaseModel):
    sdg_contribution: str
    circular_gap: str
    greenhouse_gas_eff: str

class MPSeccion1(BaseModel):
    value_unit: str
    economic_val_est: str

class MPSeccion2(BaseModel):
    structure_cost_analysis: str
    market_summary_analysis: str

class MPSeccion3(BaseModel):
    best_company: str
    potential_donors: str

class OCSeccion1(BaseModel):
    indigenous_comm: str
    biological_resources: str

class OCSeccion2(BaseModel):
    regulations: str
    certifications: str
    quality_risks: list
    waste_management: str

class BigPromptResponse(BaseModel):
    species: str
    common_name: str
    raw_organic_material: str
    main_country: str
    description: str
    known_use: str
    negative_impact: str
    source_class: str
    source_subclass: str
    biomass_class: str
    source_type: str
    trl_eu: str
    description_trans_process: str
    trans_process: str
    resulting_products: str
    industrial_app: str
    contaminants: str
    access_inte_prop: str
    patents: str
    licenced3rd: str
    technical_scalability: str
    technical_scalability_challenges: str
    req_equipment: str
    req_supplies: str
    req_skills: str
    min_scale_prod: str
    max_scale_prod: str
    logistical_stability: str
    logistical_challenges: str
    economic_stability: str
    economic_challenges: str
    annual_Availability: str
    climate_biome: str
    contribution_preservation: str
    contribution_economy: str
    sdg_contribution: str
    circular_gap: str
    greenhouse_gas_eff: str
    value_unit: str
    economic_val_est: str
    structure_cost_analysis: str
    market_summary_analysis: str
    indigenous_comm: str
    biological_resources: str
    regulations: str
    certifications: str
    quality_risks: list
    waste_management: str
    regulations: str
    certifications: str
    quality_risks: str
    waste_management: str
    references: str

prompts_format = {
    "BasicInformation": {
        "Seccion2" : BISeccion2,
        "Seccion3" : BISeccion3
    },
    "TransformationProcess": {
        "Seccion1": TPSeccion1,
        "Seccion2" : TPSeccion2,
        "Seccion3" : TPSeccion3
    },
    "Scalability": {
        "Seccion1" : ScaSeccion1,
        "Seccion2" : ScaSeccion2,
        "Seccion3" : ScaSeccion3,
        "Seccion4" : ScaSeccion4,
        "Seccion5" : ScaSeccion5
    },
    "SustainableDevelopment": {
        "Seccion1" : SDSeccion1,
        "Seccion2" : SDSeccion2
    },
    "MarketPotential": {
        "Seccion1" : MPSeccion1,
        "Seccion2" : MPSeccion2,
        "Seccion3" : MPSeccion3
    },
    "OtherConsiderations": {
        "Seccion1" : OCSeccion1,
        "Seccion2" : OCSeccion2
    }

}
