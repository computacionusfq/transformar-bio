# code/

| Carpeta | Contenido | Estado |
|---|---|---|
| [`portal/`](portal/) | Aplicación web transformar.bio: frontend (React), API (TypeScript sobre AWS Lambda), carga de catálogos y documentación de despliegue, más el contrato de la API | **Completo**: los cuatro repositorios originales de EL-BID — ver su [README](portal/README.md) |
| [`genai-pipeline/`](genai-pipeline/) | Pipeline de IA generativa de la Fase 2 (Python) | **Listo** |

## genai-pipeline/

El pipeline que redactó oportunidades con modelos de lenguaje y las cargó al
portal como borradores para su curación. Su descripción para no programadores
está en el sitio de archivo (página «Pipeline de IA»); la técnica, en su
[`README.md`](genai-pipeline/README.md).

**Procedencia.** Es el contenido versionado del repositorio de desarrollo de la
USFQ (rama `developer`, último commit `e83b4d1` del 17-mar-2026), con la
documentación en su última versión de trabajo. Entra **sin historial de git**:
el historial podía arrastrar claves de versiones anteriores (decisión R7).

**Qué se excluyó**

| Excluido | Por qué |
|---|---|
| Resultados generados (`output*/`, `database_*`) y registros | Ya los excluía el propio proyecto. Son borradores de IA sin curar: publicarlos expondría referencias no verificadas |
| `docs/CLEANUP_PLAN.md` | Lista de tareas interna de la refactorización, ya ejecutada |
| Configuración local del editor y del agente; estadísticas de uso de la base de producción | Locales o internos |

**Qué se limpió.** No había claves de API, contraseñas ni el servidor de la
base. Se sustituyeron el usuario real de la base de datos (`your_db_user`) y el
correo institucional de la cuenta de IA (`transformarai@example.invalid`, que es
la cuenta de IA en la copia anonimizada de [`data/`](../data/), de modo que una
carga de prueba contra esa copia funciona). La verificación comparó todos los
archivos con los valores reales de las credenciales, sin imprimirlos.

**Capa de Claude Code (`claude_code_agents/`), rehecha en oct-2026.** El experimento
original (mar-2026, nunca versionado) hacía que cada agente reimplementara en lenguaje
natural una etapa del pipeline. Se rehízo: las etapas ejecutan el código Python
probado; dos agentes revisores aportan lo que el pipeline no tenía —validación contra
el contrato del formulario del portal y verificación de referencias en CrossRef—, y
un hook impide cargas sin confirmación y la exposición de claves. Detalle, pruebas y
diferencias con el original en su [README](genai-pipeline/claude_code_agents/README.md).

**Lo que encontró en la salida de la Fase 2:** las 41 oportunidades generadas en
septiembre de 2025 incumplen el contrato del portal (tipos de campo y longitudes), y
en una muestra de 30 referencias con DOI ninguna se pudo verificar (19 DOI de otros
artículos, 11 inexistentes).

**Correcciones al código.** `pipeline/format_converter.py` guardaba la disponibilidad
anual como «días» (365 por defecto, porque nunca encontraba la clave que buscaba); ahora
compone el campo de 12 bits de meses que usa el portal a partir de los meses que listan
los modelos. Los demás errores de tipo del conversor se documentan, no se corrigen.

**Qué se añadió.** Tres dependencias que el código importa y faltaban en
`requirements.txt` (`openpyxl`, `psycopg2-binary`, `fpdf2`). El código compila y
`python3 run_pipeline.py --help` funciona.

**Versiones fijadas (noviembre de 2026).** `requirements.txt` fija las versiones exactas
del entorno con que se ejecutó el pipeline (Python 3.13), igual que en la versión
publicada en `EL-BID`.
