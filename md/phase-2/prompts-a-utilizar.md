---
title: "Prompts para consulta de información sobre biomasa"
phase: "2"
type: "docx"
date: "2026-06-09"
original: "no publicado: nombra a personas o trae datos de contacto"
conversion: "docling 2.139.0 (tablas e imágenes)"
redactions: 0
images: 0
images_withheld: 0
selection: "Historia de los prompts (metodología); se publica la conversión"
generated_by: "scripts/antecedentes/publicar_wp3.py"
---

# Prompts para consulta de información sobre biomasa
BASIC INFORMATION

Return a table with specie, common names, the name of the raw organic material, and the main country it is mainly produced of Natural Biomass, from Vegetable plaiting materials, vegetable products not elsewhere specified or included from Agricultural residues from the subclass Husks from Latin America and the Caribbean? Please this information as a json object with fields (table name Biomass): specie, common\_name, raw\_organic\_material, and main\_country

Given specie, give me the biomass Description, known use or transformation, any negative impact and Source Class and source Subclass.Provide this answer in a json object principal node name: specie and the data attributes description, known\_use, negative\_impact, source\_class, source\_subclass.

Taking in account specie give me the Biomass Class Source Type and the readiness of the technology needed to make a high value transformation of this biomass possible.Do not include traditional uses of the biomass except if the method includes some level of modern technological application.Provide this answer in a json object principal node name: specie and the data attributes biomass\_class, source\_type, tlr\_eu.

TRANSFORMATION PROCESS

  
Given specie biomass and tlr\_eu give me a brief description of the Transformation Process with it's respective references and what is the result. Include it's respective references in APA format 7th edition. Provide this answer in a json object principal node name: specie and the data attributes description\_trans\_process, evidence\_references, resulting\_products, references\_seccion1.

Given resulting\_products give me Industrial Applications and if there's any contaminant that could affect the transformation process or result. Include it's respective references in APA format 7th edition.Provide this answer in a json object having as principal node name: specie and the data attributes industrial\_app, contaminants, references\_seccion2.

From this industrial\_app, is there free access to intellectual property regarding of the transformation process, is there any patents on the process or has it been licenced to any Third-Party? Answer yes, no or unsure.Include it's respective references in APA format 7th edition.Provide this answer in a json object principal node name: specie and the data attributes access\_inte\_prop, patents, licenced3rd, references\_seccion3.

SCALABILITY

  
resulting\_products with this service/product, is it technically Scalable? if yes what would the challenges be? What about the equipment, supplies and skills required to make it possible?Include it's respective references in APA format 7th edition. Provide this answer in a json object principal node name: specie and the data attributes technical\_scalability (Yes, Not Yet), technical\_scalability\_challenges, req\_equipment, req\_supplies, req\_skills, references\_seccion1.

resulting\_products with this service/product, what would be the minimal scale production and the maximum production Volume. Include it's respective references in APA format 7th editionProvide this answer in a json object principal node name: specie and the data attributes min\_scale\_prod, max\_scale\_prod, references\_seccion2.

resulting\_products with this service/product, is there a logistical Scalability feasibility? (Yes, Not yet), if yes, what would be it's challenges?If not yet, please specify the main barriers, gaps and possible solutions. Include it's respective references in APA format 7th edition.Provide this answer in a json object principal node name: specie and the data attributes logical\_stability, logistical\_challenges, references\_seccion3.

resulting\_products for this service/product, is there a economical Scalability feasibility? Please consider various aspects as processing cots, main cost drivers, main and complementary raw material prices. if yes, what would be it's challenges? If not yet, please specify the main barriers, gaps and possible solutions. Include it's respective references in APA format 7th edition.Provide this answer in a json object principal node name: specie and the data attributes economic\_stability, economic\_challenges, references\_seccion4.

specie for this specie, for the biomass needed for this transformation process tell me the Annual Availability (what months the biomass is available or being produced) and the climate or biome for it.Provide this answer in a json object principal node name: specie and the data attributes annual\_av, references\_seccion5.

SUSTAINABLE DEVELOPMENT

  
With this industrial\_app, does this transformation contribute or could contribute to the preservation or revalorization of the species and Could it Contribute to the circular economy?Provide this answer in a json object principal node name: specie and the data attributes contribution\_preservation, contribution\_economy, references\_seccion1.

With this industrial\_app, does this transformation contribute to any ODS? Also does it close circularity gaps, replace materials of fuel origin and reduce greenhouse gases effect?Provide this answer in a json object principal node name: specie and the data attributes ods\_contribution, circular\_gap, greenhouse\_eff, references\_seccion2.

MARKET POTENTIAL

  
Process: description\_trans\_process. How much would the production cost and how much would be the economic Value per Unit Estimation? What unit is used for the estimation? Include a detailed explanation of the Transformation to reach that value, including unit conversions. Include it's respective references in APA format 7th edition.Provide this answer in a json object principal node name: specie and the data attributes value\_unit, economic\_val\_est, references\_seccion1.

With this resulting\_products, what would be the structure cost analysis and the market summary analysis for this product? Use real data and include the date of the data source. Include it's respective references in APA format 7th edition. Provide this answer in a json object principal node name: specie and the data attributes structure\_cost\_an, market\_analysis\_sum, references\_seccion2.

With this resulting\_products, what is the best company in the industry that is doing something similar and give me potential donors and financing institutions to develop such transformation in Latin America and the Caribbeans. Include it's respective references in APA format 7th edition.Provide this answer in a json object principal node name: specie and the data attributes best\_company, potential\_donors, references\_seccion3.

OTHER CONSIDERATIONS

  
For this resulting\_products, what would be the role of the local and indigenous communities in the production of the biomass, would we need permits to access this biological and genetic resources to develop such transformation in Latin America and the Caribbeans or to use biomass derived from Latin America and the Caribbeans. Include it's respective references in APA format 7th edition.Provide this answer in a json object principal node name: specie and the data indigenous\_comm, biological\_resources, references\_seccion1.

For this resulting\_products, what are the regulations, certifications, quality risks and waste management around this product to develop such transformation in Latin America and the Caribbeans or to use the raw material biomass derived from Latin America and the Caribbeans? Provide references in APA format 7th edition.Provide this answer in a json object principal node name: specie and the data regulations, certifications, quality\_risks and waste\_management, references\_seccion2.
