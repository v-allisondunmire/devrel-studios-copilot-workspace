[CmdletBinding()]
param(
    [Parameter(Mandatory)][string[]]$Path,
    [Parameter(Mandatory)][string]$OutputDirectory,
    [switch]$ValidateWithWord,
    [switch]$BandingOnly
)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$w = 'http://schemas.openxmlformats.org/wordprocessingml/2006/main'
$bandingStyle = [xml](Get-Content -LiteralPath (Join-Path $PSScriptRoot '..\references\table-banding.xml') -Raw)

function Read-Part($Zip, $Name) {
    $entry = $Zip.GetEntry($Name)
    if (-not $entry) { return $null }
    $reader = [IO.StreamReader]::new($entry.Open())
    try { return [xml]$reader.ReadToEnd() } finally { $reader.Dispose() }
}

function Write-Part($Zip, $Name, $Xml) {
    $entry = $Zip.GetEntry($Name)
    if ($entry) { $entry.Delete() }
    $entry = $Zip.CreateEntry($Name)
    $writer = [IO.StreamWriter]::new($entry.Open(), [Text.UTF8Encoding]::new($false))
    try { $writer.Write($Xml.OuterXml) } finally { $writer.Dispose() }
}

function Get-Text($Node, $Namespaces) {
    ($Node.SelectNodes('.//w:t', $Namespaces) | ForEach-Object InnerText) -join ''
}

function Set-AttributeValue($Node, $Name, $Value) {
    $null = $Node.SetAttribute($Name, $w, [string]$Value)
}

function Get-Properties($Node, $Name, $Namespaces) {
    $properties = $Node.SelectSingleNode("w:$Name", $Namespaces)
    if (-not $properties) {
        $properties = $Node.OwnerDocument.CreateElement('w', $Name, $w)
        $null = $Node.PrependChild($properties)
    }
    return $properties
}

function Set-Child($Parent, $Name, $Attributes, $Namespaces) {
    foreach ($old in @($Parent.SelectNodes("w:$Name", $Namespaces))) {
        $null = $Parent.RemoveChild($old)
    }
    $child = $Parent.OwnerDocument.CreateElement('w', $Name, $w)
    foreach ($key in $Attributes.Keys) {
        Set-AttributeValue $child $key $Attributes[$key]
    }
    $null = $Parent.AppendChild($child)
    return $child
}

function Set-Font($Node, $Size, $Namespaces, [switch]$Header) {
    foreach ($run in $Node.SelectNodes('.//w:r', $Namespaces)) {
        $properties = Get-Properties $run 'rPr' $Namespaces
        $null = Set-Child $properties 'rFonts' @{ascii='Calibri'; hAnsi='Calibri'} $Namespaces
        $null = Set-Child $properties 'sz' @{val=$Size} $Namespaces
        $null = Set-Child $properties 'szCs' @{val=$Size} $Namespaces
        if ($Header) {
            $null = Set-Child $properties 'b' @{} $Namespaces
            $null = Set-Child $properties 'color' @{val='FFFFFF'} $Namespaces
        }
    }
}

function Get-Profile($Headers) {
    $key = ($Headers -join '|').ToLowerInvariant()
    switch -Regex ($key) {
        '^production leads\|daily call / wrap\|catering$' {
            return @(4000, 3500, 3300)
        }
        '^location & parking\|studio etiquette\|' {
            if ($Headers.Count -eq 3) { return @(4000, 3500, 3300) }
        }
        '^position\|name\|(?:gal )?phone\|email\|call time' {
            if ($Headers.Count -eq 5) { return @(2500, 1700, 1700, 2560, 2340) }
        }
        '^name\|session day\(s\)\|session code\(s\)\|email\|call time' {
            if ($Headers.Count -eq 5) { return @(2376, 1296, 1944, 3564, 1620) }
        }
        '^name\|role\|email\|call time' {
            if ($Headers.Count -eq 4) { return @(2300, 2300, 3700, 2500) }
        }
        '^name\|(?:gal )?phone\|email\|call time' {
            if ($Headers.Count -eq 4) { return @(2300, 2100, 3900, 2500) }
        }
        '^name\|email\|call time' {
            if ($Headers.Count -eq 3) { return @(3000, 4800, 3000) }
        }
        '^time[^|]*\|session code\(s\)\|session / activity\|presenters / hosts\|type$' {
            return @(1944, 1056, 3912, 2592, 1296)
        }
        '^time[^|]*\|action$' {
            return @(2400, 8400)
        }
    }
    throw "Unsupported table schema: $($Headers -join ' | '). Prepare the table using references\layout.md first."
}

function Format-MapTable($Table, $Namespaces) {
    $rows = @($Table.SelectNodes('w:tr', $Namespaces))
    if ($rows.Count -ne 1) { throw 'Maps must share one non-splitting table row.' }
    $cells = @($rows[0].SelectNodes('w:tc', $Namespaces))
    $pictures = @($Table.SelectNodes('.//*[local-name()="blip"]'))
    if ($cells.Count -notin @(1, 2) -or $pictures.Count -ne $cells.Count) {
        throw 'Use one map per cell in a one- or two-column map table.'
    }
    foreach ($cell in $cells) {
        $inline = @($cell.SelectNodes('.//*[local-name()="inline"]'))
        if ($inline.Count -ne 1) { throw 'Each map must be an inline image, not a floating image.' }
        $extent = $inline[0].SelectSingleNode('./*[local-name()="extent"]')
        $limit = if ($cells.Count -eq 2) { 3200400 } else { 6400800 }
        if (-not $extent -or [long]$extent.cx -gt $limit -or [long]$extent.cx -le 0 -or [long]$extent.cy -le 0) {
            throw 'Resize maps proportionally to fit their cells before formatting; retain all annotations.'
        }
        $properties = Get-Properties $cell 'tcPr' $Namespaces
        foreach ($shading in @($properties.SelectNodes('w:shd', $Namespaces))) {
            $null = $properties.RemoveChild($shading)
        }
        $null = Set-Child $properties 'vAlign' @{val='top'} $Namespaces
        $null = Set-Child $properties 'tcW' @{w=(10800 / $cells.Count); type='dxa'} $Namespaces
    }
    $rowProperties = Get-Properties $rows[0] 'trPr' $Namespaces
    $null = Set-Child $rowProperties 'cantSplit' @{} $Namespaces
    $properties = Get-Properties $Table 'tblPr' $Namespaces
    $null = Set-Child $properties 'tblW' @{w=10800; type='dxa'} $Namespaces
    $null = Set-Child $properties 'tblLayout' @{type='fixed'} $Namespaces
    $grid = $Table.SelectSingleNode('w:tblGrid', $Namespaces)
    if ($grid) { $null = $Table.RemoveChild($grid) }
    $grid = $Table.OwnerDocument.CreateElement('w', 'tblGrid', $w)
    foreach ($cell in $cells) {
        $column = $Table.OwnerDocument.CreateElement('w', 'gridCol', $w)
        Set-AttributeValue $column 'w' (10800 / $cells.Count)
        $null = $grid.AppendChild($column)
    }
    $null = $Table.InsertAfter($grid, $properties)
    $borders = Set-Child $properties 'tblBorders' @{} $Namespaces
    foreach ($side in @('top', 'left', 'bottom', 'right', 'insideH', 'insideV')) {
        $null = Set-Child $borders $side @{val='nil'} $Namespaces
    }
    return $pictures.Count
}

function Set-TableBanding($Table, $Namespaces) {
    $properties = Get-Properties $Table 'tblPr' $Namespaces
    $style = Set-Child $properties 'tblStyle' @{val='ProductionCallSheetBanding'} $Namespaces
    $null = $properties.PrependChild($style)
    $null = Set-Child $properties 'tblLook' @{val='0420'; firstRow='1'; lastRow='0'; firstColumn='0'; lastColumn='0'; noHBand='0'; noVBand='1'} $Namespaces
    $null = Set-Child $properties 'tblStyleRowBandSize' @{val=1} $Namespaces
    foreach ($override in @($Table.SelectNodes('.//w:cnfStyle | w:tblPr/w:shd | w:tr/w:trPr/w:shd | w:tr/w:tc/w:tcPr/w:shd', $Namespaces))) {
        $null = $override.ParentNode.RemoveChild($override)
    }
}

function Format-Table($Table, $Widths, $Namespaces) {
    $xml = $Table.OwnerDocument
    Set-TableBanding $Table $Namespaces
    $properties = Get-Properties $Table 'tblPr' $Namespaces
    $null = Set-Child $properties 'tblW' @{w=10800; type='dxa'} $Namespaces
    $null = Set-Child $properties 'tblLayout' @{type='fixed'} $Namespaces
    $borders = Set-Child $properties 'tblBorders' @{} $Namespaces
    foreach ($side in @('top', 'left', 'bottom', 'right', 'insideH', 'insideV')) {
        $null = Set-Child $borders $side @{val='single'; sz=4; color='CBD5DF'} $Namespaces
    }
    $margins = Set-Child $properties 'tblCellMar' @{} $Namespaces
    foreach ($side in @('top', 'bottom', 'left', 'right')) {
        $null = Set-Child $margins $side @{w=75; type='dxa'} $Namespaces
    }
    $grid = $Table.SelectSingleNode('w:tblGrid', $Namespaces)
    if ($grid) { $null = $Table.RemoveChild($grid) }
    $grid = $xml.CreateElement('w', 'tblGrid', $w)
    foreach ($width in $Widths) {
        $column = $xml.CreateElement('w', 'gridCol', $w)
        Set-AttributeValue $column 'w' $width
        $null = $grid.AppendChild($column)
    }
    $null = $Table.InsertAfter($grid, $properties)
    $rows = @($Table.SelectNodes('w:tr', $Namespaces))
    for ($i=0; $i -lt $rows.Count; $i++) {
        $rowProperties = Get-Properties $rows[$i] 'trPr' $Namespaces
        $null = Set-Child $rowProperties 'cantSplit' @{} $Namespaces
        foreach ($header in @($rowProperties.SelectNodes('w:tblHeader', $Namespaces))) {
            $null = $rowProperties.RemoveChild($header)
        }
        if ($i -eq 0) { $null = Set-Child $rowProperties 'tblHeader' @{} $Namespaces }
        $cells = @($rows[$i].SelectNodes('w:tc', $Namespaces))
        if ($cells.Count -ne $Widths.Count) { throw 'Merged or inconsistent data-table cells require preparation before formatting.' }
        for ($c=0; $c -lt $cells.Count; $c++) {
            $cellProperties = Get-Properties $cells[$c] 'tcPr' $Namespaces
            $null = Set-Child $cellProperties 'tcW' @{w=$Widths[$c]; type='dxa'} $Namespaces
            $null = Set-Child $cellProperties 'vAlign' @{val='top'} $Namespaces
            Set-Font $cells[$c] 16 $Namespaces -Header:($i -eq 0)
        }
    }
}

$sources = @($Path | ForEach-Object {
    $resolved = (Resolve-Path -LiteralPath $_).ProviderPath
    if ([IO.Path]::GetExtension($resolved) -ine '.docx') { throw "Expected a DOCX file: $resolved" }
    $resolved
})
if (-not $sources.Count) { throw 'Provide at least one call sheet.' }
if (@($sources | ForEach-Object { [IO.Path]::GetFileName($_).ToLowerInvariant() } | Select-Object -Unique).Count -ne $sources.Count) {
    throw 'Input filenames must be unique within the output folder.'
}
$output = $ExecutionContext.SessionState.Path.GetUnresolvedProviderPathFromPSPath($OutputDirectory)
foreach ($source in $sources) {
    $target = Join-Path $output ([IO.Path]::GetFileName($source))
    if (Test-Path -LiteralPath $target) { throw "Refusing to overwrite an existing file: $target" }
}
$null = New-Item -ItemType Directory -Path $output -Force
$records = [Collections.Generic.List[object]]::new()
$temporary = [Collections.Generic.List[string]]::new()
$word = $null
$wordOwned = $false
try {
    foreach ($source in $sources) {
        $sourceHash = (Get-FileHash -LiteralPath $source).Hash
        $zip = [IO.Compression.ZipFile]::OpenRead($source)
        try {
            $entry = $zip.GetEntry('word/document.xml')
            if (-not $entry) { throw "Missing Word document part: $source" }
            $reader = [IO.StreamReader]::new($entry.Open())
            try { $xml = [xml]$reader.ReadToEnd() } finally { $reader.Dispose() }
        } finally { $zip.Dispose() }
        $ns = [Xml.XmlNamespaceManager]::new($xml.NameTable)
        $ns.AddNamespace('w', $w)
        $body = $xml.SelectSingleNode('//w:body', $ns)
        if (-not $body) { throw 'Missing document body.' }
        $originalText = Get-Text $body $ns
        if ($originalText -notmatch '(?i)(Run of Show.*stage|stage.*production lead)') {
            throw 'Add the stage-source reminder in Production Notes before formatting (see references\layout.md).'
        }
        $tableCount = 0
        $mapCount = 0
        foreach ($table in $body.SelectNodes('w:tbl', $ns)) {
            if ($table.SelectNodes('.//*[local-name()="blip"]').Count) {
                if ($mapCount) { throw 'Combine maps into one side-by-side table.' }
                $mapCount = if ($BandingOnly) { $table.SelectNodes('.//*[local-name()="blip"]').Count } else { Format-MapTable $table $ns }
                continue
            }
            $headerRow = $table.SelectSingleNode('w:tr', $ns)
            if (-not $headerRow) { throw 'An empty table cannot be formatted.' }
            $headers = @($headerRow.SelectNodes('w:tc', $ns) | ForEach-Object { (Get-Text $_ $ns).Trim() })
            if (@($headers | Where-Object { $_ -match '^(Stage|Stage / location|Location)$' }).Count) {
                throw 'Remove presenter/schedule stage-location columns before formatting; retain the venue separately.'
            }
            $precedingHeading = $table.PreviousSibling
            while ($precedingHeading -and ($precedingHeading.LocalName -ne 'p' -or -not (Get-Text $precedingHeading $ns).Trim())) {
                $precedingHeading = $precedingHeading.PreviousSibling
            }
            if ($headers[0] -eq 'Name' -and @($headers | Where-Object { $_ -match '^(GAL )?Phone$' }).Count -and $precedingHeading -and
                (Get-Text $precedingHeading $ns).Trim() -eq 'PRESENTERS') {
                throw 'Presenter phone columns are not part of the call-sheet layout.'
            }
            $widths = @(Get-Profile $headers)
            if ($BandingOnly) { Set-TableBanding $table $ns } else { Format-Table $table $widths $ns }
            $tableCount++
        }
        if (-not $tableCount) { throw 'No supported call-sheet tables found.' }
        if (-not $BandingOnly) {
            $subtitleNext = $false
            $mapHeadingFound = $false
            foreach ($paragraph in $body.SelectNodes('w:p', $ns)) {
                $text = (Get-Text $paragraph $ns).Trim()
                $properties = Get-Properties $paragraph 'pPr' $ns
                if ($text -match '\|\s*CALL SHEET$') {
                    Set-Font $paragraph 24 $ns
                    $null = Set-Child $properties 'keepNext' @{} $ns
                    foreach ($run in $paragraph.SelectNodes('w:r', $ns)) {
                        $rp = Get-Properties $run 'rPr' $ns
                        $null = Set-Child $rp 'b' @{} $ns
                        $null = Set-Child $rp 'color' @{val='14547A'} $ns
                    }
                    $subtitleNext = $true
                    continue
                }
                if ($subtitleNext -and $text) {
                    Set-Font $paragraph 20 $ns
                    foreach ($run in $paragraph.SelectNodes('w:r', $ns)) {
                        $rp = Get-Properties $run 'rPr' $ns
                        $null = Set-Child $rp 'b' @{} $ns
                    }
                    $subtitleNext = $false
                }
                if ($text -match '^(PRODUCTION CREW / CONTENT|HOSTS|HOST / REHEARSAL SUPPORT|PRESENTERS|SCHEDULE.*|PRODUCTION NOTES|BUILDING (&|AND) PARKING MAPS)$') {
                    $null = Set-Child $properties 'keepNext' @{} $ns
                    Set-Font $paragraph 24 $ns
                    foreach ($run in $paragraph.SelectNodes('w:r', $ns)) {
                        $rp = Get-Properties $run 'rPr' $ns
                        $null = Set-Child $rp 'b' @{} $ns
                        $null = Set-Child $rp 'color' @{val='14547A'} $ns
                    }
                    if ($text -match '^BUILDING') {
                        $mapHeadingFound = $true
                        $next = $paragraph.NextSibling
                        while ($next -and $next.LocalName -eq 'p') {
                            $pp = Get-Properties $next 'pPr' $ns
                            $null = Set-Child $pp 'keepNext' @{} $ns
                            $next = $next.NextSibling
                        }
                    }
                }
            }
            if ($mapCount -and -not $mapHeadingFound) { throw 'Add the building/parking map heading before its table.' }
            $section = $body.SelectSingleNode('w:sectPr', $ns)
            if (-not $section) { throw 'Missing page section properties.' }
            $null = Set-Child $section 'pgSz' @{w=12240; h=15840} $ns
            $null = Set-Child $section 'pgMar' @{top=720; right=720; bottom=720; left=720; header=280; footer=280; gutter=0} $ns
        }
        if ((Get-Text $body $ns) -cne $originalText) { throw 'Formatting unexpectedly changed document text.' }
        $stage = Join-Path $output ('.callsheet-' + [guid]::NewGuid().ToString('N') + '.docx')
        $temporary.Add($stage)
        Copy-Item -LiteralPath $source -Destination $stage
        $zip = [IO.Compression.ZipFile]::Open($stage, [IO.Compression.ZipArchiveMode]::Update)
        try {
            $styles = Read-Part $zip 'word/styles.xml'
            if (-not $styles) { $styles = [xml]('<w:styles xmlns:w="' + $w + '"/>') }
            foreach ($old in @($styles.DocumentElement.ChildNodes | Where-Object { $_.LocalName -eq 'style' -and $_.GetAttribute('styleId', $w) -eq 'ProductionCallSheetBanding' })) {
                $null = $styles.DocumentElement.RemoveChild($old)
            }
            $null = $styles.DocumentElement.AppendChild($styles.ImportNode($bandingStyle.DocumentElement, $true))
            $relationships = Read-Part $zip 'word/_rels/document.xml.rels'
            $relationshipNamespace = 'http://schemas.openxmlformats.org/package/2006/relationships'
            if (-not $relationships) { $relationships = [xml]('<Relationships xmlns="' + $relationshipNamespace + '"/>') }
            $styleType = 'http://schemas.openxmlformats.org/officeDocument/2006/relationships/styles'
            $styleRelationship = @($relationships.DocumentElement.ChildNodes | Where-Object { $_.GetAttribute('Type') -eq $styleType })
            if ($styleRelationship.Count) {
                if ($styleRelationship.Count -ne 1 -or $styleRelationship[0].GetAttribute('Target') -notin @('styles.xml', '/word/styles.xml') -or $styleRelationship[0].GetAttribute('TargetMode') -eq 'External') {
                    throw 'Unsupported styles relationship; expected the internal word/styles.xml part.'
                }
            } else {
                $relationship = $relationships.CreateElement('Relationship', $relationshipNamespace)
                $relationship.SetAttribute('Id', ('rId' + [guid]::NewGuid().ToString('N')))
                $relationship.SetAttribute('Type', $styleType)
                $relationship.SetAttribute('Target', 'styles.xml')
                $null = $relationships.DocumentElement.AppendChild($relationship)
            }
            $types = Read-Part $zip '[Content_Types].xml'
            if (-not $types) { throw 'Missing package content types.' }
            if (-not @($types.DocumentElement.ChildNodes | Where-Object { $_.GetAttribute('PartName') -eq '/word/styles.xml' }).Count) {
                $type = $types.CreateElement('Override', $types.DocumentElement.NamespaceURI)
                $type.SetAttribute('PartName', '/word/styles.xml')
                $type.SetAttribute('ContentType', 'application/vnd.openxmlformats-officedocument.wordprocessingml.styles+xml')
                $null = $types.DocumentElement.AppendChild($type)
            }
            Write-Part $zip 'word/document.xml' $xml
            Write-Part $zip 'word/styles.xml' $styles
            Write-Part $zip 'word/_rels/document.xml.rels' $relationships
            Write-Part $zip '[Content_Types].xml' $types
        } finally { $zip.Dispose() }
        $records.Add([pscustomobject]@{
            Source=$source; SourceHash=$sourceHash; Staged=$stage
            Output=(Join-Path $output ([IO.Path]::GetFileName($source)))
            Tables=$tableCount; Maps=$mapCount; WordLayoutVerified=$false; Pages=$null
        })
    }
    if ($ValidateWithWord) {
        $word = New-Object -ComObject Word.Application
        if ($word.Documents.Count -ne 0) { throw 'Word returned an instance with open documents; refusing to alter or close that instance.' }
        $wordOwned = $true
        $word.Visible = $false
        $word.DisplayAlerts = 0
        foreach ($record in $records) {
            $document = $word.Documents.Open($record.Staged, $false, $false)
            try {
                $document.Repaginate()
                foreach ($table in $document.Tables) {
                    foreach ($row in $table.Rows) {
                        $end = $document.Range(($row.Range.End - 2), ($row.Range.End - 1))
                        if ($row.Range.Information(3) -ne $end.Information(3)) { throw 'A table row splits across pages.' }
                    }
                }
                if ($record.Maps) {
                    if ($document.InlineShapes.Count -ne $record.Maps) { throw 'Unexpected inline image count.' }
                    if ($record.Maps -eq 2) {
                        $left = $document.InlineShapes.Item(1)
                        $right = $document.InlineShapes.Item(2)
                        if ($left.Range.Information(3) -ne $right.Range.Information(3) -or
                            [math]::Abs($left.Range.Information(6) - $right.Range.Information(6)) -gt 3 -or
                            $left.Range.Information(5) -ge $right.Range.Information(5)) {
                            throw 'Maps are not top-aligned side by side on one page.'
                        }
                    }
                    $mapPage = $document.InlineShapes.Item(1).Range.Information(3)
                    foreach ($paragraph in $document.Paragraphs) {
                        if ($paragraph.Range.Text.Trim() -match '^BUILDING (&|AND) PARKING MAPS$' -and
                            $paragraph.Range.Information(3) -ne $mapPage) {
                            throw 'The map heading is orphaned on a different page from its maps.'
                        }
                    }
                }
                $record.Pages = $document.ComputeStatistics(2)
                for ($page=1; $page -le $record.Pages; $page++) {
                    $start = $document.GoTo(1, 1, $page).Start
                    $end = if ($page -lt $record.Pages) { $document.GoTo(1, 1, ($page + 1)).Start } else { $document.Content.End }
                    $pageText = $document.Range($start, $end).Text -replace '[\s\a\f]', ''
                    $containsImage = @($document.InlineShapes | Where-Object { $_.Range.Information(3) -eq $page }).Count -gt 0
                    if (-not $pageText -and -not $containsImage) { throw "Unexpected blank page: $page" }
                }
                $record.WordLayoutVerified = $true
            } finally {
                $document.Close(0)
                $null = [Runtime.InteropServices.Marshal]::FinalReleaseComObject($document)
            }
        }
    }
    foreach ($record in $records) {
        if ((Get-FileHash -LiteralPath $record.Source).Hash -ne $record.SourceHash) {
            throw "Source changed while formatting: $($record.Source)"
        }
        if (Test-Path -LiteralPath $record.Output) { throw "Output appeared while formatting: $($record.Output)" }
    }
    foreach ($record in $records) {
        [IO.File]::Move($record.Staged, $record.Output)
        [pscustomobject]@{
            Path=$record.Output; Tables=$record.Tables; Maps=$record.Maps
            WordLayoutVerified=$record.WordLayoutVerified; Pages=$record.Pages
        }
    }
} finally {
    if ($word) {
        if ($wordOwned) { $word.Quit() }
        $null = [Runtime.InteropServices.Marshal]::FinalReleaseComObject($word)
    }
    foreach ($file in $temporary) {
        if (Test-Path -LiteralPath $file) { Remove-Item -LiteralPath $file }
    }
}
