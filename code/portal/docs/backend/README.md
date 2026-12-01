# Backend Documentation

This repo/folder contains some information regarding the project's [backend](https://github.com/EL-BID/transformar-backend). This site was
built using [mkdocs](https://www.mkdocs.org/).

## Development

To develop this documentation you must first create a Python virtual environment in this folder:

```text
python3 -m venv ./venv
```

Then activate it, on `unix`:

```text
source ./venv/bin/activate
```

And finally install the dependencies:

```text
pip install -r requirements.txt
```

You can then start a development server with:

```text
mkdocs serve -a 0.0.0.0:8000
