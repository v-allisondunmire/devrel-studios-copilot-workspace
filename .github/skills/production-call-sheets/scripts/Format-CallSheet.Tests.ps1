[CmdletBinding()]
param([switch]$ValidateWithWord)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName System.IO.Compression.FileSystem
$formatter = Join-Path $PSScriptRoot 'Format-CallSheet.ps1'
$root = Join-Path ([IO.Path]::GetTempPath()) ('callsheet-tests-' + [guid]::NewGuid().ToString('N'))
$null = New-Item -ItemType Directory -Path $root
$files = [Collections.Generic.List[string]]::new()
$directories = [Collections.Generic.List[string]]::new()
$directories.Add($root)
$w = 'http://schemas.openxmlformats.org/wordprocessingml/2006/main'

function Assert($Condition, $Message) {
    if (-not $Condition) { throw "FAIL: $Message" }
}

function Cell($Text) {
    '<w:tc><w:tcPr><w:shd w:val="clear" w:fill="FFFF00"/><w:cnfStyle w:val="000000100000"/></w:tcPr><w:p><w:r><w:t>' + [Security.SecurityElement]::Escape($Text) + '</w:t></w:r></w:p></w:tc>'
}

function Table($Headers, $Rows) {
    $result = '<w:tbl><w:tblPr/><w:tr>'
    foreach ($header in $Headers) { $result += Cell $header }
    $result += '</w:tr>'
    foreach ($row in $Rows) {
        $result += '<w:tr>'
        foreach ($value in $row) { $result += Cell $value }
        $result += '</w:tr>'
    }
    $result + '</w:tbl>'
}

function Fixture($Name, [switch]$Recording, [switch]$Stage, [switch]$MissingNote, [switch]$Maps, [switch]$OversizeMap) {
    $path = Join-Path $root $Name
    $body = '<w:p><w:r><w:t>EXAMPLE PRODUCTION | CALL SHEET</w:t></w:r></w:p>'
    $body += '<w:p><w:r><w:t>Example production date</w:t></w:r></w:p>'
    $body += '<w:p><w:r><w:t>PRODUCTION CREW / CONTENT</w:t></w:r></w:p>'
    $crew = [Collections.Generic.List[object]]::new()
    for ($i=1; $i -le 6; $i++) {
        $crew.Add(@('Crew role', "Crew $i", 'Not supplied', "crew$i@example.test", '8:00 AM'))
    }
    $body += Table @('Position', 'Name', 'Phone', 'Email', 'Call time (PT)') $crew
    $body += '<w:p><w:r><w:t>HOSTS</w:t></w:r></w:p>'
    $body += Table @('Name', 'Email', 'Call time (PT)') @(
        ,@('Host One', 'host@example.test', '8:00 AM')
    )
    $body += Table @('Name', 'GAL phone', 'Email', 'Call time (PT)') @(
        ,@('Host Two', 'Not supplied', 'host2@example.test', '8:00 AM')
    )
    $body += '<w:p><w:r><w:t>PRESENTERS</w:t></w:r></w:p>'
    if ($Recording) {
        $body += Table @('Name', 'Role', 'Email', 'Call time (PT)') @(
            ,@('Presenter One', 'Host', 'host@example.test', '8:30 AM')
        )
        $body += Table @('Time (PT)', 'Action') @(
            ,@('9:00 AM - 10:00 AM', 'SHOOT: Example recording')
        )
    } else {
        $headers = @('Name', 'Session day(s)', 'Session code(s)', 'Email', 'Call time (PT)')
        $row = @('Presenter One', 'Day 1', 'KEY001', 'presenter@example.test', '8:30 AM')
        if ($Stage) { $headers += 'Stage / location'; $row += 'Stage TBD' }
        $body += Table $headers @(,$row)
        $body += Table @('Time (PT)', 'Session code(s)', 'Session / activity', 'Presenters / hosts', 'Type') @(
            ,@('9:00 AM - 10:00 AM', 'KEY001', 'Example session', 'Presenter One', 'In Studio')
        )
    }
    $body += '<w:p><w:r><w:t>PRODUCTION NOTES</w:t></w:r></w:p>'
    if (-not $MissingNote) {
        $note = if ($Recording) {
            'Confirm the latest stage assignment with the production lead before the recording.'
        } else {
            'Refer to the Run of Show for the most up-to-date stage locations. Stage assignments may change.'
        }
        $body += '<w:p><w:r><w:t>' + $note + '</w:t></w:r></w:p>'
    }
    if ($Maps) {
        $body += '<w:p><w:r><w:t>BUILDING &amp; PARKING MAPS</w:t></w:r></w:p>'
        $body += '<w:p><w:r><w:t>Approved venue address</w:t></w:r></w:p><w:tbl><w:tblPr/><w:tr>'
        for ($i=1; $i -le 2; $i++) {
            $mapWidth = if ($OversizeMap) { 3400000 } else { 914400 }
            $body += '<w:tc><w:tcPr/><w:p><w:r><w:t>Map ' + $i + '</w:t></w:r></w:p><w:p><w:r><w:drawing>' +
                '<wp:inline xmlns:wp="http://schemas.openxmlformats.org/drawingml/2006/wordprocessingDrawing">' +
                '<wp:extent cx="' + $mapWidth + '" cy="914400"/><wp:docPr id="' + $i + '" name="Map ' + $i + '"/>' +
                '<a:graphic xmlns:a="http://schemas.openxmlformats.org/drawingml/2006/main"><a:graphicData uri="http://schemas.openxmlformats.org/drawingml/2006/picture">' +
                '<pic:pic xmlns:pic="http://schemas.openxmlformats.org/drawingml/2006/picture"><pic:nvPicPr><pic:cNvPr id="' + $i + '" name="Map"/><pic:cNvPicPr/></pic:nvPicPr>' +
                '<pic:blipFill><a:blip r:embed="map' + $i + '"/><a:stretch><a:fillRect/></a:stretch></pic:blipFill>' +
                '<pic:spPr><a:xfrm><a:off x="0" y="0"/><a:ext cx="914400" cy="914400"/></a:xfrm><a:prstGeom prst="rect"><a:avLst/></a:prstGeom></pic:spPr>' +
                '</pic:pic></a:graphicData></a:graphic></wp:inline></w:drawing></w:r></w:p></w:tc>'
        }
        $body += '</w:tr></w:tbl>'
    }
    $parts = @{
        '[Content_Types].xml' = '<?xml version="1.0"?><Types xmlns="http://schemas.openxmlformats.org/package/2006/content-types"><Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/><Default Extension="png" ContentType="image/png"/><Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/></Types>'
        '_rels/.rels' = '<?xml version="1.0"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="office" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/officeDocument" Target="word/document.xml"/></Relationships>'
        'word/document.xml' = '<?xml version="1.0"?><w:document xmlns:w="' + $w + '" xmlns:r="http://schemas.openxmlformats.org/officeDocument/2006/relationships"><w:body>' + $body + '<w:sectPr/></w:body></w:document>'
        'word/_rels/document.xml.rels' = '<?xml version="1.0"?><Relationships xmlns="http://schemas.openxmlformats.org/package/2006/relationships"><Relationship Id="map1" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/map.png"/><Relationship Id="map2" Type="http://schemas.openxmlformats.org/officeDocument/2006/relationships/image" Target="media/map.png"/></Relationships>'
    }
    $zip = [IO.Compression.ZipFile]::Open($path, [IO.Compression.ZipArchiveMode]::Create)
    try {
        foreach ($part in $parts.GetEnumerator()) {
            $entry = $zip.CreateEntry($part.Key)
            $writer = [IO.StreamWriter]::new($entry.Open())
            try { $writer.Write($part.Value) } finally { $writer.Dispose() }
        }
        if ($Maps) {
            $entry = $zip.CreateEntry('word/media/map.png')
            $stream = $entry.Open()
            $bytes = [Convert]::FromBase64String('iVBORw0KGgoAAAANSUhEUgAAAAEAAAABCAQAAAC1HAwCAAAAC0lEQVR42mP8/x8AAusB9Wl6ZQAAAABJRU5ErkJggg==')
            try { $stream.Write($bytes, 0, $bytes.Length) } finally { $stream.Dispose() }
        }
    } finally { $zip.Dispose() }
    $files.Add($path)
    return $path
}

function Read-Xml($Path, $Part = 'word/document.xml') {
    $zip = [IO.Compression.ZipFile]::OpenRead($Path)
    try {
        $reader = [IO.StreamReader]::new($zip.GetEntry($Part).Open())
        try { return [xml]$reader.ReadToEnd() } finally { $reader.Dispose() }
    } finally { $zip.Dispose() }
}

function Output-Folder($Name) {
    $path = Join-Path $root $Name
    $directories.Add($path)
    return $path
}

function Expect-Failure($Action, $MessagePattern) {
    $failed = $false
    try { & $Action | Out-Null } catch {
        $failed = $true
        Assert ($_.Exception.Message -match $MessagePattern) "Unexpected error: $($_.Exception.Message)"
    }
    Assert $failed 'Expected an explicit failure'
}

function Assert-WordBanding($Table) {
    for ($i=1; $i -le $Table.Rows.Count; $i++) {
        $expected = if ($i -eq 1) { 8016916 } elseif ($i % 2 -eq 1) { 16315888 } else { 16777215 }
        foreach ($cell in $Table.Rows.Item($i).Cells) {
            Assert ($cell.Shading.BackgroundPatternColor -eq $expected) "Word rendered the wrong color at row $i"
        }
    }
}

try {
    $event = Fixture 'event.docx' -Maps
    $recording = Fixture 'recording.docx' -Recording
    $eventHash = (Get-FileHash -LiteralPath $event).Hash
    $recordingHash = (Get-FileHash -LiteralPath $recording).Hash
    $output = Output-Folder 'formatted'
    $results = @(& $formatter -Path @($event, $recording) -OutputDirectory $output -ValidateWithWord:$ValidateWithWord)
    Assert ($results.Count -eq 2) 'Both event and recording files must be returned'
    foreach ($result in $results) {
        $files.Add($result.Path)
        Assert ($result.WordLayoutVerified -eq $ValidateWithWord.IsPresent) 'Word validation status must be truthful'
        $xml = Read-Xml $result.Path
        $ns = [Xml.XmlNamespaceManager]::new($xml.NameTable)
        $ns.AddNamespace('w', $w)
        $original = Read-Xml (Join-Path $root ([IO.Path]::GetFileName($result.Path)))
        $before = ($original.SelectNodes('//w:t', $ns) | ForEach-Object InnerText) -join '|'
        $after = ($xml.SelectNodes('//w:t', $ns) | ForEach-Object InnerText) -join '|'
        Assert ($before -ceq $after) 'Formatting must preserve every text node'
        $table = $xml.SelectSingleNode('//w:body/w:tbl', $ns)
        $styles = Read-Xml $result.Path 'word/styles.xml'
        $style = $styles.SelectSingleNode('//w:style[@w:styleId="ProductionCallSheetBanding"]', $ns)
        Assert ($null -ne $style) 'Native automatic-banding style must exist'
        foreach ($condition in @(@('band1Horz', 'FFFFFF'), @('band2Horz', 'F0F5F8'), @('firstRow', '14547A'))) {
            $fill = $style.SelectSingleNode("w:tblStylePr[@w:type='$($condition[0])']/w:tcPr/w:shd", $ns)
            Assert ($fill.GetAttribute('fill', $w) -eq $condition[1]) "Wrong style fill for $($condition[0])"
        }
        foreach ($dataTable in $xml.SelectNodes('//w:body/w:tbl[not(.//w:drawing)]', $ns)) {
            Assert ($dataTable.SelectSingleNode('w:tblPr/w:tblStyle', $ns).GetAttribute('val', $w) -eq 'ProductionCallSheetBanding') 'Every data table must use automatic banding'
            Assert ($dataTable.SelectSingleNode('w:tblPr/w:tblLook', $ns).GetAttribute('noHBand', $w) -eq '0') 'Horizontal bands must be enabled'
            Assert ($dataTable.SelectNodes('.//w:shd | .//w:cnfStyle', $ns).Count -eq 0) 'Direct fills and stale row conditions must not mask automatic banding'
        }
        $rows = @($table.SelectNodes('w:tr', $ns))
        for ($i=0; $i -lt $rows.Count; $i++) {
            Assert ($null -ne $rows[$i].SelectSingleNode('w:trPr/w:cantSplit', $ns)) 'Rows must not split'
        }
        Assert ($null -ne $rows[0].SelectSingleNode('w:trPr/w:tblHeader', $ns)) 'Header must repeat'
        $width = ($table.SelectNodes('w:tblGrid/w:gridCol', $ns) | ForEach-Object { [int]$_.GetAttribute('w', $w) } | Measure-Object -Sum).Sum
        Assert ($width -eq 10800) 'Table must use the full standard width'
        Assert ($xml.SelectSingleNode('//w:sectPr/w:pgMar', $ns).GetAttribute('left', $w) -eq '720') 'Page margins must match'
        $paragraphs = @($xml.SelectNodes('//w:body/w:p', $ns))
        Assert ($paragraphs[0].SelectSingleNode('w:r/w:rPr/w:sz', $ns).GetAttribute('val', $w) -eq '24') 'Title must use the shared size'
        Assert ($paragraphs[1].SelectSingleNode('w:r/w:rPr/w:sz', $ns).GetAttribute('val', $w) -eq '20') 'Subtitle must use the shared size'
    }
    Assert ((Get-FileHash -LiteralPath $event).Hash -eq $eventHash) 'Event source must remain unchanged'
    Assert ((Get-FileHash -LiteralPath $recording).Hash -eq $recordingHash) 'Recording source must remain unchanged'
    Write-Output 'PASS: event and recording formatting, automatic banding, stale-fill removal, source preservation, headers, margins, and widths'

    $eventResult = $results | Where-Object { $_.Path -like '*event.docx' }
    $xml = Read-Xml $eventResult.Path
    $ns = [Xml.XmlNamespaceManager]::new($xml.NameTable); $ns.AddNamespace('w', $w)
    $map = @($xml.SelectNodes('//w:body/w:tbl', $ns) | Where-Object { $_.SelectNodes('.//*[local-name()="blip"]').Count })[0]
    Assert ($map.SelectNodes('.//w:shd', $ns).Count -eq 0) 'Maps must not be banded'
    Assert ($map.SelectNodes('.//*[local-name()="blip"]').Count -eq 2) 'Both maps must survive'
    Assert ($map.SelectNodes('w:tblGrid/w:gridCol', $ns).Count -eq 2) 'Map layout must have two equal columns'
    Write-Output 'PASS: map table and images preserved without roster shading'

    $againFolder = Output-Folder 'again'
    $again = & $formatter -Path $eventResult.Path -OutputDirectory $againFolder
    $files.Add($again.Path)
    Assert ((Read-Xml $again.Path).OuterXml -ceq $xml.OuterXml) 'Repeated formatting must be idempotent'
    Assert ((Read-Xml $again.Path 'word/styles.xml').OuterXml -ceq (Read-Xml $eventResult.Path 'word/styles.xml').OuterXml) 'Repeated formatting must not duplicate the style'
    Write-Output 'PASS: formatting is idempotent'

    $bandOnly = & $formatter -Path $event -OutputDirectory (Output-Folder 'banding-only') -BandingOnly
    $files.Add($bandOnly.Path)
    $bandXml = Read-Xml $bandOnly.Path
    $originalXml = Read-Xml $event
    Assert ($bandXml.SelectSingleNode('//w:sectPr', $ns).OuterXml -ceq $originalXml.SelectSingleNode('//w:sectPr', $ns).OuterXml) 'Banding-only mode must preserve page settings'
    Assert ($bandXml.SelectNodes('//w:rPr | //w:tblGrid | //w:tcW', $ns).Count -eq 0) 'Banding-only mode must not reformat text or widths'
    Assert ($bandXml.SelectSingleNode('//w:body/w:tbl[last()]', $ns).OuterXml -ceq $originalXml.SelectSingleNode('//w:body/w:tbl[last()]', $ns).OuterXml) 'Banding-only mode must leave the entire map table untouched'
    Write-Output 'PASS: banding-only repair preserves page settings, fonts, widths, and maps'

    if ($ValidateWithWord) {
        $editingPath = Join-Path $root 'editing.docx'
        $files.Add($editingPath)
        Copy-Item -LiteralPath ($results | Where-Object { $_.Path -like '*recording.docx' }).Path -Destination $editingPath
        $word = New-Object -ComObject Word.Application
        $wordOwned = $false
        $editingDoc = $null
        try {
            if ($word.Documents.Count) { throw 'Word returned an instance with open documents.' }
            $wordOwned = $true
            $word.Visible = $false
            $word.DisplayAlerts = 0
            $editingDoc = $word.Documents.Open($editingPath, $false, $false)
            Assert-WordBanding $editingDoc.Tables.Item(1)
            $null = $editingDoc.Tables.Item(1).Rows.Add($editingDoc.Tables.Item(1).Rows.Item(3))
            Assert-WordBanding $editingDoc.Tables.Item(1)
            $editingDoc.Save()
            $editingDoc.Close(0)
            $null = [Runtime.InteropServices.Marshal]::FinalReleaseComObject($editingDoc)
            $editingDoc = $word.Documents.Open($editingPath, $false, $false)
            Assert-WordBanding $editingDoc.Tables.Item(1)
            $editingDoc.Tables.Item(1).Rows.Item(3).Delete()
            Assert-WordBanding $editingDoc.Tables.Item(1)
            $null = $editingDoc.Tables.Item(1).Rows.Add($editingDoc.Tables.Item(1).Rows.Item(2))
            Assert-WordBanding $editingDoc.Tables.Item(1)
            $editingDoc.Tables.Item(1).Rows.Item(2).Delete()
            Assert-WordBanding $editingDoc.Tables.Item(1)
            $editingDoc.Save()
            $editingDoc.Close(0)
            $null = [Runtime.InteropServices.Marshal]::FinalReleaseComObject($editingDoc)
            $editingDoc = $word.Documents.Open($editingPath, $false, $false)
            Assert-WordBanding $editingDoc.Tables.Item(1)
        } finally {
            if ($editingDoc) {
                $editingDoc.Close(0)
                $null = [Runtime.InteropServices.Marshal]::FinalReleaseComObject($editingDoc)
            }
            if ($wordOwned) { $word.Quit() }
            $null = [Runtime.InteropServices.Marshal]::FinalReleaseComObject($word)
        }
        Write-Output 'PASS: Word recalculates every cell after middle/first data-row insertion, deletion, saving, and reopening'
    }

    Expect-Failure { & $formatter -Path $event -OutputDirectory $output } 'Refusing to overwrite'
    Write-Output 'PASS: existing output cannot be overwritten'

    $stage = Fixture 'stage.docx' -Stage
    $stageFolder = Output-Folder 'stage-rejected'
    Expect-Failure { & $formatter -Path $stage -OutputDirectory $stageFolder } 'Remove presenter/schedule stage'
    Assert (@(Get-ChildItem -LiteralPath $stageFolder -File).Count -eq 0) 'Rejected documents must leave no output'
    Write-Output 'PASS: stage columns are rejected, not silently deleted'

    $oversize = Fixture 'oversize-map.docx' -Maps -OversizeMap
    $oversizeFolder = Output-Folder 'oversize-rejected'
    Expect-Failure { & $formatter -Path $oversize -OutputDirectory $oversizeFolder } 'Resize maps proportionally'
    Assert (@(Get-ChildItem -LiteralPath $oversizeFolder -File).Count -eq 0) 'Oversized maps must not be clipped or published'
    Write-Output 'PASS: oversized maps are rejected rather than clipped or losing annotations'

    $missing = Fixture 'missing-note.docx' -MissingNote
    $batchFolder = Output-Folder 'batch-rejected'
    Expect-Failure { & $formatter -Path @($recording, $missing) -OutputDirectory $batchFolder } 'stage-source reminder'
    Assert (@(Get-ChildItem -LiteralPath $batchFolder -File).Count -eq 0) 'Failed batch must clean staged copies and publish nothing'
    Write-Output 'PASS: missing stage reminder blocks the batch without partial publication'
} finally {
    foreach ($file in $files) {
        if (Test-Path -LiteralPath $file) { Remove-Item -LiteralPath $file }
    }
    foreach ($directory in @($directories | Sort-Object Length -Descending)) {
        if (Test-Path -LiteralPath $directory) { Remove-Item -LiteralPath $directory }
    }
}
