param([string]$VivadoBin='Y:/APP/APP_code/Xilinx/Vivado/2023.2/bin')
$ErrorActionPreference='Stop'
Push-Location (Join-Path $PSScriptRoot 'sim')
try {
 $files=(Get-ChildItem (Join-Path $PSScriptRoot 'rtl/*.v')).FullName
 & "$VivadoBin/xvlog.bat" @files fixed_tb.v units_tb.v *> compile.log
 if($LASTEXITCODE -ne 0){throw 'Compilation failed'}
 foreach($name in @('fixed','units')) {
  & "$VivadoBin/xelab.bat" "${name}_tb" -s "${name}_sim" --timescale 1ns/1ps *> "${name}_elaborate.log"
  if($LASTEXITCODE -ne 0){throw "Elaboration failed: $name"}
  & "$VivadoBin/xsim.bat" "${name}_sim" -runall -log "${name}_test.log" *> "${name}_console.log"
  if($LASTEXITCODE -ne 0){throw "Simulation failed: $name"}
  if(!(Select-String -Path "${name}_test.log" -Pattern '^PASS ' -Quiet)){throw "No PASS result: $name"}
  Select-String -Path "${name}_test.log" -Pattern '^PASS '
 }
} finally {Pop-Location}
