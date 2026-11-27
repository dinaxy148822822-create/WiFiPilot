from pathlib import Path
import re,sys
p=Path(sys.argv[1])
text=p.read_text(errors="replace") if p.exists() else "No compiler log found"
text=re.sub(r"\x1b\[[0-9;]*m","",text)[-14000:]
text=text.replace("%","%25").replace("\r","%0D").replace("\n","%0A")
print("::error title=DEB build diagnostics::"+text)
