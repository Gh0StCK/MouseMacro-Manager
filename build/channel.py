"""Generate verified legacy and EXE channel files separately from main."""
import hashlib
import json
from pathlib import Path
import re
import subprocess
import sys

HERE = Path(__file__).resolve().parent


def blob(name):
    return subprocess.check_output(["git", "show", "HEAD:"+name],cwd=HERE.parent)


def channel(pin, test_url=None):
    assert re.fullmatch("[0-9a-f]{64}", pin)
    manifest=json.loads(blob("update.json"))
    version=manifest["version"]
    assert re.fullmatch(r"\d+\.\d+\.\d+(?:-preview\.\d+)?", version)
    files={name:blob(name) for name in manifest["files"]}
    assert all(hashlib.sha256(data).hexdigest()==manifest["files"][name] for name,data in files.items())
    main="MouseMacro_WebView.ahk"
    marker=b'ErrorLogPath := A_ScriptDir'
    assert files[main].count(marker)==1
    hashes=",\n        ".join('"'+name.replace("/","\\")+'", "'+sha+'"' for name,sha in manifest["files"].items() if name!=main)
    bridge=blob("build/LegacyBridge.ahk").decode("utf-8-sig").replace("@PIN@",pin).replace("@VERSION@",version).replace("@HASHES@",hashes)
    if test_url:
        assert test_url.startswith("http://127.0.0.1:")
        bridge=bridge.replace('https://github.com/Gh0StCK/MouseMacro-Manager/releases/download/v" version "',test_url)
    files[main]=files[main].replace(marker,bridge.encode()+b"\n"+marker)
    manifest["files"][main]=hashlib.sha256(files[main]).hexdigest()
    files["update.json"]=(json.dumps(manifest,indent=2)+"\n").encode()
    files["portable.json"]=(json.dumps(dict(channel="portable-x64",version=version,sha256=pin),indent=2)+"\n").encode()
    return files


if __name__=="__main__":
    dest=Path(sys.argv[2])
    dest.mkdir(exist_ok=False)
    files=channel(sys.argv[1])
    for name in ("update.json","portable.json","MouseMacro_WebView.ahk"):
        (dest/name).write_bytes(files[name])
