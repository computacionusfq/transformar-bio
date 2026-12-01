# site/

Sitio estático de archivo de Transformar.bio, publicado en **GitHub Pages**. Es la
cara pública del acervo cuando el portal dinámico se apaga: presenta el proyecto
y su cierre, ofrece el catálogo de oportunidades en inglés, español y portugués,
y conduce al repositorio. No necesita servidor ni base de datos, y sigue en línea
cuando el dominio `transformar.bio` expira.

## Cómo se genera

```bash
python3 site/build.py                         # → site/_site/ (no se versiona)
python3 -m http.server -d site/_site 8000     # vista previa en http://localhost:8000
```

`build.py` usa solo la biblioteca estándar de Python. Lee dos fuentes del
repositorio:

- la instantánea más reciente de `raw/portal-export/<fecha>/`, con los datos y
  las imágenes de las oportunidades;
- `opportunities/index.csv`, del que toma los nombres de página, que son los
  mismos que los de las páginas Markdown.

**Imágenes elegidas en el cierre.** Nueve oportunidades conservaban en el portal su
imagen genérica (`1.jpg`). Para el sitio se eligió en el cierre, para cada una, una
de las 20 imágenes de la biblioteca del propio portal
(`code/portal/webapp/public/static/img/transformations/`), relacionada con su biomasa
o su producto. La elección y su motivo están en
[`opportunities/pictures.csv`](../opportunities/pictures.csv), que usan también las
páginas Markdown, y cada página lo declara en su procedencia. La instantánea de `raw/`
no cambia.

Si Pillow está instalado, reduce las imágenes para la web; si no, las copia tal
cual. El workflow `.github/workflows/pages.yml` construye y publica el sitio con
cada cambio en `main` que afecte a esas fuentes o a `site/`.

| Ruta publicada | Contenido |
|---|---|
| `/` | Envía a cada visitante a su idioma (inglés por defecto) |
| `/{en,es,pt}/` | Portada: el proyecto, sus fases, qué se conserva y dónde |
| `/{en,es,pt}/history.html` | Historia del proyecto: el problema, la cronología de las tres fases, cómo funcionaba el portal, cifras (de `data/row-counts.csv` y del corpus) y lo que deja. Textos en `site/history.py` |
| `/{en,es,pt}/methodology.html` | Metodología de curación: principios y criterios (guía del curador de la Fase 1), las seis secciones, el flujo de revisión del portal, cifras de curación calculadas del corpus y la evaluación de la IA de la Fase 2. Textos en `site/methodology.py` |
| `/{en,es,pt}/pipeline.html` | El pipeline de IA generativa de la Fase 2: arquitectura en siete pasos, modelos, estrategias de prompting, resultados, limitaciones conocidas del código y cómo ejecutarlo. Contenido en `site/guides.py` |
| `/{en,es,pt}/archive.html` | Guía para usar el acervo y su wiki: en GitHub, como vault de Obsidian o con un agente de IA; mapa de carpetas, búsqueda por front-matter (grep, Python), consulta de la base y convenciones. Contenido en `site/guides.py` |
| `/{en,es,pt}/opportunities/` | Catálogo filtrable por texto, país, fuente de biomasa, madurez tecnológica y ODS. Los filtros quedan en la URL (`?country=EC`) y, sin JavaScript, se ve el catálogo completo |
| `/{en,es,pt}/opportunities/<slug>.html` | Ficha de cada oportunidad, con su procedencia y enlace a su fuente Markdown |
| `/404.html` | Redirige las direcciones del portal antiguo: `/transformation/<id>` a su ficha, `/explore` al catálogo, `/about` a la historia; las rutas de cuentas, a la portada |

Las páginas de contenido (`history.py`, `methodology.py`, `guides.py`) separan el texto del generador; `guides.py` usa bloques genéricos (`h2`, `p`, `cards`, `steps`, `flow`, `table`, `code`, `note`…) que `build.py` sabe dibujar, así que una página nueva no requiere tocar el generador más allá de registrarla.

## Enlaces: nada depende de la dirección final

- **Dentro del sitio**, todos los enlaces y recursos son relativos. Por eso el mismo
  sitio funciona en la raíz de un dominio y bajo una ruta de proyecto de GitHub Pages
  (`<organización>.github.io/<repositorio>/`), se llame como se llame.
- **Del sitio al repositorio** no pueden ser relativos, porque están en servidores
  distintos. En lugar de escribir la dirección, `site/repo.py` la deduce al construir:
  la variable `TRANSFORMAR_REPO_URL` si se quiere forzar; si no, el repositorio que
  ejecuta GitHub Actions (`GITHUB_REPOSITORY`); si no, el remoto `origin` del clon; y
  solo si no hay nada de eso, el hogar permanente del acervo. El sitio publicado desde
  un repositorio enlaza a ese mismo repositorio. Los enlaces usan la referencia `HEAD`,
  que GitHub resuelve a la rama por defecto, así que tampoco dependen de su nombre.
- **Entre páginas Markdown del repositorio**, siempre rutas relativas (lo comprueba
  `wiki/check.py`).

`site/check.py` verifica que todos los enlaces al repositorio vayan a una sola
dirección, usen `HEAD` y apunten a archivos y carpetas que existen.

Mover el repositorio de organización o renombrarlo no requiere tocar nada: el
siguiente build lo sigue. `python3 site/repo.py` dice qué dirección se usaría y por qué.

## Identidad y recursos

- **Identidad visual del portal original:** verde de marca `#00CE7C`, tipografía
  Plus Jakarta Sans e imágenes de portada. Los logotipos y las imágenes se
  descargaron del propio portal.
- **Tipografía alojada en el sitio** (`static/fonts/`, licencia SIL OFL 1.1 en
  `OFL.txt`): no se carga nada de terceros.
- **Sin cookies ni analítica.**

## Para publicar

1. En el repositorio: **Settings → Pages → Source: GitHub Actions**. Mientras el
   repositorio sea privado, el workflow construye y verifica el sitio pero no lo
   publica (para publicarlo desde un repositorio privado, en un plan que lo permita:
   variable del repositorio `PUBLISH_PRIVATE_PAGES` = `true`).
2. No hay ninguna dirección que ajustar: el sitio enlaza al repositorio que lo
   construye (ver «Enlaces», arriba).
3. **Dominio `transformar.bio`**, mientras esté vigente (vence el 13-dic-2026). Dos vías:
   - **Redirección** (sin configurar nada en Pages): una regla del DNS (*Redirect
     Rule* en Cloudflare) envía `transformar.bio/<ruta>` a
     `<organización>.github.io/<repositorio>/<ruta>`, y `404.html` resuelve las direcciones
     del portal antiguo. Al vencer el dominio no hay que hacer nada.
   - **Dominio propio en Pages**: verificar el dominio en la organización, escribirlo
     en Settings → Pages → Custom domain y apuntar el DNS a GitHub Pages (registros
     `A`/`AAAA` del dominio raíz, `CNAME` de `www` a `<organización>.github.io`, sin proxy).
     **Si el dominio no se renueva, hay que quitarlo de Pages antes de que venza**:
     con un dominio propio configurado, la dirección `github.io` remite a él.
4. **Verificar antes de publicar:** `python3 site/check.py` (también corre en el
   workflow): enlaces internos, ausencia de rutas absolutas y de recursos de
   terceros, las páginas de todas las oportunidades y las redirecciones del portal
   antiguo en los dos dominios.
5. **Nuevas oportunidades:** basta con añadir una instantánea a `raw/portal-export/`
   y regenerar `opportunities/`; el sitio se reconstruye solo.
