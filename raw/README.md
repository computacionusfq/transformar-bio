# raw/

Fuentes originales. **Inmutables**: no se editan; una versión nueva entra como
archivo o carpeta nueva.

| Carpeta | Contenido |
|---|---|
| [`portal-export/`](portal-export/) | Instantáneas fechadas de las oportunidades publicadas en el portal, en JSON, tal como las servía su base de datos, con las imágenes que vivían en el dominio |
| [`expert-edited/`](expert-edited/) | Contribuciones que **no llegaron a publicarse** en el portal, con las correcciones de su última revisión experta. Van aparte de las publicadas: ver su [README](expert-edited/README.md) |
| [`phase-1/`](phase-1/) | Documentos originales de la Fase 1 (2022–2023) seleccionados para publicación: guías de calidad de datos para curadores, preguntas frecuentes, diseños de la aplicación web, el I Informe y anexos técnicos del II Informe |
| [`phase-2/`](phase-2/) | Documentos originales de la Fase 2 (2024–2026): informe inicial, plantilla de evaluación, presentación y los informes generados por los modelos de lenguaje que evaluaron los especialistas |
| [`MANIFEST.csv`](MANIFEST.csv) | Un registro por documento publicado: fase, título, tipo, fecha, original, conversión, redacciones y motivo de la selección |

**Qué se publica.** Solo contenido público (informes, productos aprobados,
metodología, presentaciones), nunca documentos contractuales ni financieros, ni datos
personales. De los 2.384 originales de las dos fases se publican 40: 32 con su
original y 8 solo como conversión a Markdown en [`md/`](../md/), porque el original
nombra a personas o trae datos de contacto. Los nombres se sustituyen por su rol.

**Limpieza de los originales.** A cada original publicado se le quitaron los datos
personales que no se ven: el autor y «modificado por» de los metadatos y los
comentarios de revisión. El texto es idéntico al del documento fuente.

**Los informes generados por modelos** (`biomass_report_*`, `biomasses_report_*`)
contienen referencias inventadas: documentan el experimento de la Fase 2, no son
fuentes. Su evaluación está en los informes de esa fase.

*Generado por el proceso de selección del cierre (WP3); no editar a mano.*
