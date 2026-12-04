#!/usr/bin/env bash
set -euo pipefail
ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"

python3 - "$ROOT" <<'PY'
from pathlib import Path
import re
import sys

root = Path(sys.argv[1])
app = root / "app/principal.py"
source = app.read_text()
if "/api/erro" not in source:
    raise SystemExit("Não encontrei a rota /api/erro em app/principal.py")
import_line = "from prometheus_fastapi_instrumentator import Instrumentator\n"
if import_line not in source:
    anchor = "from pydantic import BaseModel, Field\n"
    if anchor not in source:
        raise SystemExit("Não encontrei o ponto esperado dos imports em app/principal.py")
    source = source.replace(anchor, import_line + anchor, 1)
block = '''\n\nInstrumentator(\n    should_group_status_codes=False,\n    should_ignore_untemplated=True,\n    excluded_handlers=["/metrics"],\n).instrument(api).expose(api, include_in_schema=False)\n'''
if "Instrumentator(" not in source:
    pattern = re.compile(r"(?ms)^api = FastAPI\(.*?^\)\n")
    source, count = pattern.subn(lambda match: match.group(0) + block, source, count=1)
    if count != 1:
        raise SystemExit("Não encontrei a criação de FastAPI em app/principal.py")
app.write_text(source)

requirements = root / "requirements.txt"
text = requirements.read_text()
package = "prometheus-fastapi-instrumentator==8.1.0"
if package not in text:
    requirements.write_text(text.rstrip() + "\n" + package + "\n")

service = root / "charts/ufla-shop/templates/service.yaml"
text = service.read_text()
label = '    environment: {{ .Release.Namespace | quote }}\n'
if label not in text:
    anchor = "    app.kubernetes.io/name: ufla-shop\n"
    if anchor not in text:
        raise SystemExit("Não encontrei o label esperado em service.yaml")
    text = text.replace(anchor, anchor + label, 1)
    service.write_text(text)

for app_file in sorted((root / "argocd/applications").glob("ufla-shop-*.yaml")):
    text = app_file.read_text()
    if "targetRevision: checkpoint-02" in text:
        app_file.write_text(text.replace("targetRevision: checkpoint-02", "targetRevision: atividade-12"))
    elif "targetRevision: atividade-12" not in text:
        raise SystemExit(f"targetRevision inesperada em {app_file}")

readme = root / "README.md"
section = root / "README-atividade-12.md"
readme_text = readme.read_text()
section_text = section.read_text().strip()
if "## Atividade 12 — observabilidade" not in readme_text:
    readme.write_text(readme_text.rstrip() + "\n\n" + section_text + "\n")

print("API instrumentada; dependency, Service e Argo Applications atualizados.")
PY
