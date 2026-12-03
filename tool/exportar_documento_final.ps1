# Genera el PDF del documento final usando Microsoft Word.
# Uso: powershell -ExecutionPolicy Bypass -File tool/exportar_documento_final.ps1

$ErrorActionPreference = 'Stop'
$root = Split-Path -Parent $PSScriptRoot
$docx = Join-Path $root 'docs\DOCUMENTO_FINAL_TLAPALERIA.docx'
$pdf = Join-Path $root 'docs\DOCUMENTO_FINAL_TLAPALERIA.pdf'
$log = Join-Path $env:TEMP 'tlapaleria_exportacion_pdf.log'

function Write-Log($message) {
    $line = "$(Get-Date -Format 'HH:mm:ss') $message"
    Add-Content -Path $log -Value $line -Encoding UTF8
    Write-Host $line
}

Set-Content -Path $log -Value 'Inicio de exportación' -Encoding UTF8
Write-Log "DOCX: $docx"
Write-Log "PDF: $pdf"

if (-not (Test-Path $docx)) {
    throw "No existe el DOCX: $docx. Ejecuta primero: python tool/generar_documento_final.py"
}

$word = $null
$doc = $null
try {
    Write-Log 'Creando Word.Application'
    $word = New-Object -ComObject Word.Application
    $word.Visible = $false
    $word.DisplayAlerts = 0
    Write-Log 'Abriendo DOCX'
    $doc = $word.Documents.Open([string]$docx, $false, $false)
    Write-Log "Documento abierto; páginas: $($doc.ComputeStatistics(2))"
    Write-Log 'Exportando a PDF'
    $doc.ExportAsFixedFormat([string]$pdf, 17, $false)
    Write-Log 'PDF exportado'
    $doc.Close($false)
    $doc = $null
    Write-Log 'Documento cerrado'
}
finally {
    if ($doc -ne $null) { $doc.Close($false) }
    if ($word -ne $null) { $word.Quit() }
    Write-Log 'Word cerrado'
}
Write-Log 'Fin'
