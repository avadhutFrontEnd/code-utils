# Java Code With Harry - Study Session Launcher
# Opens Chrome playlist, notes folders, Obsidian, Cursor, then lets you
# pick playlist videos to open in POTPlayer (clipboard fallback).

$ErrorActionPreference = "Continue"

$PlaylistUrl = "https://www.youtube.com/playlist?list=PLu0W_9lII9agS67Uits0UnJyrYiXhDS6q"
$PotPlayer = "C:\Program Files\DAUM\PotPlayer\PotPlayerMini64.exe"
$Chrome = "C:\Program Files\Google\Chrome\Application\chrome.exe"
# Same as SpringBootPart_1.ps1 / JavaCourseCWM.ps1
$selectedProfile = "Profile 4"
$Obsidian = "$env:LOCALAPPDATA\Obsidian\Obsidian.exe"
$CursorCmd = "cursor"

$FolderChapterNotes = "C:\Users\Avadhut\Desktop\git\8. Java Spring Boot\java\code with Harry Java\Java_ChapterWise_Notes"
$FolderMyNotes = "C:\Users\Avadhut\Desktop\git\8. Java Spring Boot\java\code with Harry Java\Java programming (My Notes)"
$FolderCursor = "C:\Users\Avadhut\Desktop\OfficeDataGDriveSync\Obsidean\Avadhut Notes FolderSync\Avadhut Notes Google Drive\1. Web Development\0. Java\Java Code With Harry"
$FolderTranscript = "C:\Users\Avadhut\Desktop\CWH-Java-Transcripts\txt"

# Embedded playlist (CodeWithHarry Java Tutorials For Beginners In Hindi)
$Videos = @(
    @{ N = 1; Id = 'ntLJmHOJ0ME'; Title = 'Introduction to Java + Installing Java JDK and IntelliJ IDEA for Java' }
    @{ N = 2; Id = 'zIdg7hkqNE0'; Title = 'Basic Structure of a Java Program: Understanding our First Java Hello World Program' }
    @{ N = 3; Id = 'X0zdAG7gfgs'; Title = 'Java Tutorial: Variables and Data Types in Java Programming' }
    @{ N = 4; Id = 'b2VJmyarV3I'; Title = 'Java Tutorial: Literals in Java' }
    @{ N = 5; Id = 'HRfmLqqvzUs'; Title = 'Java Tutorial: Getting User Input in Java' }
    @{ N = 6; Id = 'C5me8SeuW9M'; Title = 'Java Programming Exercise 1: CBSE Board Percentage Calculator' }
    @{ N = 7; Id = 'd9oF3MNzmuk'; Title = 'Java Tutorial: Chapter 1- Practice Set | Java Practice Problems With Solution' }
    @{ N = 8; Id = 'pnn2VTSr1Ko'; Title = 'Java Tutorial: Operators, Types of Operators & Expressions in Java' }
    @{ N = 9; Id = 'vh16INx13h4'; Title = 'Java Tutorial: Associativity of Operators in Java' }
    @{ N = 10; Id = 'xGsUs3XQ0t0'; Title = 'Java Tutorial:  Data Type of Expressions & Increment/Decrement Operators' }
    @{ N = 11; Id = 'HQxKktmOXQY'; Title = 'Java Tutorial: Exercise 1 - Solutions + Shoutouts' }
    @{ N = 12; Id = 'WC7B7LffdkI'; Title = 'Java Tutorial: Chapter 2 - Practice Set (Java Practice Questions)' }
    @{ N = 13; Id = 'tem1bKt2Osc'; Title = 'Java Tutorial: Introduction to Strings' }
    @{ N = 14; Id = '1SJK4Y4axXs'; Title = 'Java Tutorial: String Methods in Java' }
    @{ N = 15; Id = 'MO3GfaHwHsw'; Title = 'Java Practice Questions on Strings: Practice Set on Java Strings (Must Solve!)' }
    @{ N = 16; Id = 'YPK6NYMJt_A'; Title = 'Java Conditionals: If-else Statement in Java' }
    @{ N = 17; Id = 'Y-c8gQV2Tuw'; Title = 'Java Tutorial: Relational and Logical Operators in Java' }
    @{ N = 18; Id = 'hdOtQSuPBRY'; Title = 'Java Tutorial: Switch Case Statements in Java' }
    @{ N = 19; Id = 'lGHzXsEoUkM'; Title = 'Java Tutorial: Practice Questions On Conditionals & Switch Case' }
    @{ N = 20; Id = 'UClkmZOZhhs'; Title = 'Java Programming Exercise 2: Rock, Paper Scissors Game in Java' }
    @{ N = 21; Id = 'GE5C_So1y00'; Title = 'Java Tutorial: While Loops in Java' }
    @{ N = 22; Id = 'XFyNiI6ozO0'; Title = 'Java Tutorial: The do-while loop in Java' }
    @{ N = 23; Id = 'XHgC6Md8L9o'; Title = 'Java Tutorial: The for Loop in Java' }
    @{ N = 24; Id = 'HguqMkdIkcs'; Title = 'Java Tutorial: break and continue in Java' }
    @{ N = 25; Id = 'zY87HRloM18'; Title = 'Java tutorial: Practice Questions on Loops' }
    @{ N = 26; Id = 'qMePCtjeqB4'; Title = 'Java Tutorial: Introduction to Arrays' }
    @{ N = 27; Id = '-AJGE_8htCI'; Title = 'Java Tutorial: For Each Loop in Java' }
    @{ N = 28; Id = 'CfqjAKN-AwI'; Title = 'Java Tutorial: Multidimensional Arrays in Java' }
    @{ N = 29; Id = 'XDlxr2wYNfU'; Title = 'Java Tutorial: Practice Questions on Arrays in Java' }
    @{ N = 30; Id = '1etC1g0HNBg'; Title = 'How to Make IntelliJ IDEA look Amazing!' }
    @{ N = 31; Id = 't6e5AyYWLFw'; Title = 'Java Tutorial: Methods in Java' }
    @{ N = 32; Id = 'pFaB68naMiU'; Title = 'Java Tutorial: Method Overloading in Java' }
    @{ N = 33; Id = 'PpRpiMReGXY'; Title = 'Java Tutorial: Variable Arguments (VarArgs) in Java' }
    @{ N = 34; Id = 'QLbG77JngYc'; Title = 'Java Tutorial: Recursion in Java' }
    @{ N = 35; Id = 'VXR3HKRg51w'; Title = 'Java Tutorial: Practice Questions on Java Methods' }
    @{ N = 36; Id = '5OrZpBbGKgc'; Title = 'Java Tutorial: Introduction to Object Oriented Programming' }
    @{ N = 37; Id = 'HHWPcyFmw2o'; Title = 'Java Tutorial: Basic Terminologies in Object Oriented Programming' }
    @{ N = 38; Id = '0HIR0rzj8pQ'; Title = 'Java Tutorial: Creating Our Own Java Class' }
    @{ N = 39; Id = 'wQZCbojRawg'; Title = 'Java Tutorial: Basic Questions on Object Oriented Programming' }
    @{ N = 40; Id = '25zw-ljLLw0'; Title = 'Java Tutorial: Access modifiers, getters & setters in Java' }
    @{ N = 41; Id = '5XF_POby0Q0'; Title = 'Java Tutorial: Exercise 2 - Solution and Shoutouts' }
    @{ N = 42; Id = 'Fxj4n8En8lw'; Title = 'Java Tutorial: Constructors in Java' }
    @{ N = 43; Id = '2heXAHrmmsk'; Title = 'Java Exercise 3: Guess the Number (OOPs Edition)' }
    @{ N = 44; Id = 'N3Xu1rO6feY'; Title = 'Java Tutorial: Exercise on Access Modifiers and Constructors' }
    @{ N = 45; Id = 'XSuybcFfLx4'; Title = 'Inheritance in Java' }
    @{ N = 46; Id = '-b-_NNlCcng'; Title = 'Constructors in Inheritance in Java' }
    @{ N = 47; Id = 'R1SXNJElXHo'; Title = 'this and super keyword in Java' }
    @{ N = 48; Id = 'DSZI90Db24I'; Title = 'Method Overriding in Java' }
    @{ N = 49; Id = 'qbXNFOuD9k4'; Title = 'Dynamic Method Dispatch in Java' }
    @{ N = 50; Id = 'rfKz08bClBA'; Title = 'Java Tutorial: Exercise 3 - Solutions & Shoutouts' }
    @{ N = 51; Id = 'iOaDMWkmc3Q'; Title = 'Java Tutorial: Exercise 4 - Online Library' }
    @{ N = 52; Id = 'dm_bclqGhuc'; Title = 'Java Tutorial: Exercise & Practice Questions on Inheritance' }
    @{ N = 53; Id = 'vqV22AszAdw'; Title = 'Java Tutorial: Abstract Class & Abstract Methods' }
    @{ N = 54; Id = 'VYhmL038G1I'; Title = 'Java Tutorial: Introduction to Interfaces' }
    @{ N = 55; Id = 'qZEFslUVfx0'; Title = 'Java Tutorial: Abstract Classes Vs Interfaces' }
    @{ N = 56; Id = 'HnaVobvfSyc'; Title = 'Why multiple inheritance is not supported in java?' }
    @{ N = 57; Id = 'D4TYED_gKTE'; Title = 'Java Interfaces Example & Default Methods' }
    @{ N = 58; Id = 'F_CrLyz5xW4'; Title = 'Inheritance in Interfaces' }
    @{ N = 59; Id = '08u8RlXca2I'; Title = 'Java Tutorial: Polymorphism in Interfaces' }
    @{ N = 60; Id = '-1ibsVnP64Q'; Title = 'Java Practice Questions on Abstract Classes & Interfaces' }
    @{ N = 61; Id = 'VysxZDROr64'; Title = 'Java Exercise 4: Solution & Shoutouts!' }
    @{ N = 62; Id = 'jtXJP_BqXes'; Title = 'Interpreted vs Compiled Languages!' }
    @{ N = 63; Id = 'luxOkCvJBcQ'; Title = 'Is Java interpreted or compiled?' }
    @{ N = 64; Id = 'k7TwStbkK70'; Title = 'Packages in Java' }
    @{ N = 65; Id = 'av816KIz8nM'; Title = 'Java Tutorial: Creating Packages in Java' }
    @{ N = 66; Id = 'vgg9T4_0CNA'; Title = 'Access Modifiers in Java' }
    @{ N = 67; Id = 'MvmZgflfT8M'; Title = 'Practice Set on Java Package & Access Modifiers' }
    @{ N = 68; Id = 'QjwtW7GHjcY'; Title = 'Java Exercise 5: Creating a Custom Package' }
    @{ N = 69; Id = 'YDH7f9dTXAs'; Title = 'Multithreading in Java' }
    @{ N = 70; Id = 'b_h4-_j6JmY'; Title = 'Creating a Thread by Extending Thread class' }
    @{ N = 71; Id = '7wpFNKnCpiQ'; Title = 'Creating a Java Thread Using Runnable Interface' }
    @{ N = 72; Id = '9O9tTS6LseI'; Title = 'Java Thread Life Cycle' }
    @{ N = 73; Id = 'DAHHFj39RRY'; Title = 'Constructors from Thread class in Java' }
    @{ N = 74; Id = '0s46eRixwnk'; Title = 'Java Thread Priorities' }
    @{ N = 75; Id = 'rVDWb0stlfQ'; Title = 'Java Thread Methods' }
    @{ N = 76; Id = 'AKuu92ELIrE'; Title = 'Java Tutorial: Practice Questions on Thread' }
    @{ N = 77; Id = 'O5mEqyUzRVA'; Title = 'Exercise 5: Solution & Shoutouts!' }
    @{ N = 78; Id = 'ZovnoASlIaE'; Title = 'Errors & Exception in Java' }
    @{ N = 79; Id = 'gtszMcGWW10'; Title = 'Syntax Errors, Runtime Errors & Logical Errors in Java (Demo)' }
    @{ N = 80; Id = 'bMhDwdT5AHw'; Title = 'Try Catch Block in Java' }
    @{ N = 81; Id = 'UXvMSMnYAzE'; Title = 'Handling Specific Exceptions in Java' }
    @{ N = 82; Id = 'To6tsfRADL4'; Title = 'Nested Try-Catch in Java' }
    @{ N = 83; Id = 'UZIIY5CK0TM'; Title = 'The Exception class in Java' }
    @{ N = 84; Id = 'sOcZgWyoQuk'; Title = 'Throw vs Throws in Java' }
    @{ N = 85; Id = 'a0TkfbAGuKw'; Title = 'Finally Block in Java & Why is it needed!' }
    @{ N = 86; Id = 'iH9Hkh9C-YM'; Title = 'Practice Set on Errors & Exceptions' }
    @{ N = 87; Id = '93CDUtPjCPk'; Title = 'Java Exercise 6: Custom Calculator | Java Practice Question' }
    @{ N = 88; Id = 's8yrPZlvNP0'; Title = 'Java Collections Framework' }
    @{ N = 89; Id = 'M5DlD4VMNO8'; Title = 'Collections Hierarchy in Java' }
    @{ N = 90; Id = '3HO65WF1sPY'; Title = 'How to View Java Documentation (Correct Way)' }
    @{ N = 91; Id = 'hxUGjnVaPgE'; Title = 'ArrayList in Java: Demo & Methods' }
    @{ N = 92; Id = 'eAyUSV164Ro'; Title = 'LinkedList in Java: Demo & Methods' }
    @{ N = 93; Id = '07HKJO4B96M'; Title = 'ArrayDeque in Java' }
    @{ N = 94; Id = 'JVdMD3r7dSs'; Title = 'Hashing in Java' }
    @{ N = 95; Id = 'tqC_U2Y7rr4'; Title = 'HashSet in Java' }
    @{ N = 96; Id = 'PCJRuBQa4Pk'; Title = 'Date and Time in Java' }
    @{ N = 97; Id = 'AykO23IwSLw'; Title = 'The Date Class in Java' }
    @{ N = 98; Id = '5v2XK-HIRnc'; Title = 'Calendar Class in Java' }
    @{ N = 99; Id = '2a6zZBrT92o'; Title = 'GregorianCalendar class & TimeZone in java' }
    @{ N = 100; Id = 'LfxKvn2Ri4E'; Title = 'java.time API - Classes & Methods' }
)

function Show-List([int]$from = 1, [int]$to = 0) {
    if ($to -le 0) { $to = $Videos.Count }
    $Videos | Where-Object { $_.N -ge $from -and $_.N -le $to } | ForEach-Object {
        "{0,3}. {1}" -f $_.N, $_.Title
    }
}

function Show-Commands([int]$currentVideo = 1) {
    Write-Host ""
    Write-Host "--------------------------------------------" -ForegroundColor DarkCyan
    Write-Host " HOW TO USE (type one of these and press Enter)" -ForegroundColor Yellow
    Write-Host "--------------------------------------------" -ForegroundColor DarkCyan
    Write-Host "  2            Open video number 2 in POTPlayer" -ForegroundColor White
    Write-Host "  15           Open video number 15 in POTPlayer" -ForegroundColor White
    Write-Host "  n            Play NEXT video" -ForegroundColor White
    Write-Host "  p            Play PREVIOUS video" -ForegroundColor White
    Write-Host "  c 3          Copy video 3 URL only (then Ctrl+U in POTPlayer)" -ForegroundColor White
    Write-Host "  l            List ALL video titles" -ForegroundColor White
    Write-Host "  l 20 40      List videos from 20 to 40" -ForegroundColor White
    Write-Host "  h            Show this help again" -ForegroundColor White
    Write-Host "  q            Quit / exit script" -ForegroundColor White
    Write-Host "--------------------------------------------" -ForegroundColor DarkCyan
    Write-Host (" Playlist: {0} videos | Current: #{1}" -f $Videos.Count, $currentVideo) -ForegroundColor Cyan
    Write-Host " Tip: after finishing a video, come back here and type the next number (or n)." -ForegroundColor DarkGray
    Write-Host ""
}

function Open-InPotPlayer([string]$url) {
    if (-not (Test-Path $PotPlayer)) {
        Write-Host "POTPlayer not found at: $PotPlayer" -ForegroundColor Red
        return $false
    }
    try {
        Start-Process -FilePath $PotPlayer -ArgumentList $url
        return $true
    } catch {
        Write-Host "Failed to start POTPlayer: $_" -ForegroundColor Red
        return $false
    }
}

function Copy-Url([string]$url) {
    Set-Clipboard -Value $url
    Write-Host "Copied to clipboard. In POTPlayer: Ctrl+U then Ctrl+V + Enter" -ForegroundColor Yellow
}

function Play-Video([int]$n, [switch]$CopyOnly) {
    $v = $Videos | Where-Object { $_.N -eq $n } | Select-Object -First 1
    if (-not $v) {
        Write-Host "No video #$n (valid: 1-$($Videos.Count))" -ForegroundColor Red
        return $false
    }
    $url = "https://www.youtube.com/watch?v=$($v.Id)"
    Write-Host ""
    Write-Host ("[{0}] {1}" -f $v.N, $v.Title) -ForegroundColor Cyan
    Write-Host $url -ForegroundColor DarkGray

    if ($CopyOnly) {
        Copy-Url $url
        return $true
    }

    $ok = Open-InPotPlayer $url
    if ($ok) {
        Write-Host "Opened in POTPlayer." -ForegroundColor Green
        Set-Clipboard -Value $url
        Write-Host "(Also copied to clipboard as backup)" -ForegroundColor DarkGray
    } else {
        Copy-Url $url
    }
    return $true
}

# Same helper as SpringBootPart_1.ps1 / JavaCourseCWM.ps1
function Open-ChromeWithProfile {
    param (
        [string]$Profile,
        [string[]]$Urls
    )
    if (-not (Test-Path -LiteralPath $Chrome)) {
        Write-Warning "Chrome not found at $Chrome"
        return
    }
    $chromeArgs = @("--profile-directory=`"$Profile`"") + $Urls
    Start-Process $Chrome -ArgumentList $chromeArgs
}

function Start-StudyEnvironment {
    Write-Host "Opening study environment..." -ForegroundColor Green

    # Playlist in Chrome (Profile 4 — same as Spring Boot / Java CWM scripts)
    Open-ChromeWithProfile -Profile $selectedProfile -Urls @($PlaylistUrl)
    Write-Host "Chrome: playlist opened with profile: $selectedProfile" -ForegroundColor Green

    if (Test-Path $FolderChapterNotes) { Start-Process explorer.exe -ArgumentList "`"$FolderChapterNotes`"" }
    else { Write-Host "Missing: $FolderChapterNotes" -ForegroundColor Yellow }

    if (Test-Path $FolderMyNotes) { Start-Process explorer.exe -ArgumentList "`"$FolderMyNotes`"" }
    else { Write-Host "Missing: $FolderMyNotes" -ForegroundColor Yellow }

    if(Test-Path $FolderTranscript) { Start-Process explorer.exe -ArgumentList "`"$FolderTranscript`"" }
    else { Write-Host "Missing: $FolderTranscript" -ForegroundColor Yellow }

    if (Test-Path $Obsidian) { Start-Process -FilePath $Obsidian }
    else { Start-Process "obsidian://" }

    if (Test-Path $FolderCursor) {
        & $CursorCmd $FolderCursor
    } else {
        Write-Host "Missing Cursor folder: $FolderCursor" -ForegroundColor Yellow
    }


    Write-Host "Done opening apps/folders." -ForegroundColor Green
    Write-Host ""
}

# ---- main ----
Clear-Host
Write-Host "============================================" -ForegroundColor Magenta
Write-Host "  Java CWH Study Launcher + POTPlayer Picker" -ForegroundColor Magenta
Write-Host "============================================" -ForegroundColor Magenta
Write-Host ""

Start-StudyEnvironment

$current = 1

while ($true) {
    # Always show commands so you (and others) know what to type
    Show-Commands -currentVideo $current
    $userInput = Read-Host "Type a command"
    if ([string]::IsNullOrWhiteSpace($userInput)) { continue }
    $cmd = $userInput.Trim()

    if ($cmd -eq "q" -or $cmd -eq "quit" -or $cmd -eq "exit") { break }

    if ($cmd -eq "h" -or $cmd -eq "help" -or $cmd -eq "?") {
        continue  # loop reprints Show-Commands
    }

    if ($cmd -eq "l" -or $cmd -eq "list") {
        Show-List
        Write-Host ""
        Write-Host "Press Enter to continue..." -ForegroundColor DarkGray
        [void](Read-Host)
        continue
    }

    if ($cmd -match '^l\s+(\d+)\s+(\d+)$') {
        Show-List -from ([int]$Matches[1]) -to ([int]$Matches[2])
        Write-Host ""
        Write-Host "Press Enter to continue..." -ForegroundColor DarkGray
        [void](Read-Host)
        continue
    }

    if ($cmd -eq "n" -or $cmd -eq "next") {
        $current = [Math]::Min($current + 1, $Videos.Count)
        [void](Play-Video $current)
        continue
    }

    if ($cmd -eq "p" -or $cmd -eq "prev") {
        $current = [Math]::Max($current - 1, 1)
        [void](Play-Video $current)
        continue
    }

    if ($cmd -match '^c\s+(\d+)$') {
        $n = [int]$Matches[1]
        if (Play-Video $n -CopyOnly) { $current = $n }
        continue
    }

    if ($cmd -match '^\d+$') {
        $n = [int]$cmd
        if (Play-Video $n) { $current = $n }
        continue
    }

    Write-Host ""
    Write-Host "Unknown command: '$cmd'" -ForegroundColor Red
    Write-Host "Valid examples: 2 | c 2 | n | p | l | h | q" -ForegroundColor Yellow
    Write-Host "Press Enter to see commands again..." -ForegroundColor DarkGray
    [void](Read-Host)
}

Write-Host "Bye. Good study session!" -ForegroundColor Green
