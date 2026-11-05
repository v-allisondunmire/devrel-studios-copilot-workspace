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
    '<w:tc><w:tcPr/><w:p><w:r><w:t>' + [Security.SecurityElement]::Escape($Text) + '</w:t></w:r></w:p></w:tc>'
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

function Read-Xml($Path) {
    $zip = [IO.Compression.ZipFile]::OpenRead($Path)
    try {
        $reader = [IO.StreamReader]::new($zip.GetEntry('word/document.xml').Open())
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
        $rows = @($table.SelectNodes('w:tr', $ns))
        for ($i=0; $i -lt $rows.Count; $i++) {
            $expected = if ($i -eq 0) { '14547A' } elseif ($i % 2 -eq 0) { 'F0F5F8' } else { 'FFFFFF' }
            foreach ($cell in $rows[$i].SelectNodes('w:tc', $ns)) {
                Assert ($cell.SelectSingleNode('w:tcPr/w:shd', $ns).GetAttribute('fill', $w) -eq $expected) "Wrong fill at row $i"
            }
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
    Write-Output 'PASS: event and recording formatting, six-row banding, source preservation, headers, margins, and widths'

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
    Write-Output 'PASS: formatting is idempotent'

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
