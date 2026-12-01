# Cómo contribuir

Transformar.bio es un **acervo de archivo**: el portal se cerró en 2026 y este
repositorio conserva su corpus, su documentación, su código y un respaldo
anonimizado de su base de datos. No tiene un equipo de mantenimiento permanente,
pero las contribuciones que mejoren lo archivado son bienvenidas.

## Qué contribuciones encajan

- **Correcciones al corpus**: un dato erróneo en una oportunidad, una referencia rota,
  una traducción automática equivocada. Las páginas de [`opportunities/`](opportunities/)
  se **generan**: no se editan a mano. Abre un *issue* con la oportunidad (`id`), el
  campo y la corrección con su fuente.
- **Mejoras de documentación** en los README, la wiki o el diccionario de datos.
- **Reutilización del código**: adaptaciones del frontend en [`code/portal/`](code/portal/)
  o del pipeline en [`code/genai-pipeline/`](code/genai-pipeline/).
- **Nuevas oportunidades**: el esquema para ampliar el acervo está en
  [`CLAUDE.md`](CLAUDE.md). Una oportunidad nueva debe pasar por la curación de un
  especialista antes de integrarse.

## Qué no se acepta

- Cambios en [`raw/`](raw/): las fuentes son inmutables. Una versión nueva entra como
  archivo o carpeta nueva.
- Datos personales (correos, teléfonos, nombres sin consentimiento) o claves de
  cualquier tipo, tampoco en el historial.
- Contenidos generados por IA sin revisión de un especialista.

## Pasos

1. Haz un *fork* del repositorio.
2. Haz tus cambios en una rama propia. Si tocas el corpus o el sitio, ejecuta
   `python3 opportunities/check.py` y `python3 site/build.py`.
3. Abre un *pull request* que explique qué cambia y por qué, con las fuentes.

Los *pull requests* pasan por los análisis automáticos del BID (SonarQube Cloud y
GitGuardian). Si la herramienta te fue útil aunque no contribuyas, cuéntanos tu
experiencia en un *issue* o en code@iadb.org.

### Atribuciones

Indica en el *pull request* tu usuario y tu organización para añadirlos a la lista de
contribuciones del README.

## Código de conducta

Este proyecto tiene un [Código de Conducta](CODE_OF_CONDUCT.md). Esperamos que todas
las personas que participen lo respeten.

## Limitación de responsabilidades

El BID no será responsable, bajo circunstancia alguna, de daño ni indemnización, moral o patrimonial; directo o indirecto; accesorio o especial; o por vía de consecuencia, previsto o imprevisto, que pudiese surgir:

i. Bajo cualquier teoría de responsabilidad, ya sea por contrato, infracción de derechos de propiedad intelectual, negligencia o bajo cualquier otra teoría; y/o

ii. A raíz del uso de la Herramienta Digital, incluyendo, pero sin limitación de potenciales defectos en la Herramienta Digital, o la pérdida o inexactitud de los datos de cualquier tipo. Lo anterior incluye los gastos o daños asociados a fallas de comunicación y/o fallas de funcionamiento de computadoras, vinculados con la utilización de la Herramienta Digital.
