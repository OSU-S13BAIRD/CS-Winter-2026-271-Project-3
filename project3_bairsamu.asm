TITLE Temperature Tool     (Proj3_Bairsamu.asm)

; Author: Samuel Baird
; Last Modified: 02/04/2026
; OSU email address: bairsamu@oregonstate.edu
; Course number/section:   CS271 Section 400
; Project Number: 3                Due Date: 02/08/2026
; Description: This program collects temperature readings in Celsius from the user,
;              validates each input to be in range [-30, 50], categorizes temperatures
;              as Cold (<0), Cool (0-15), Warm (16-30), or Hot (>30), and displays
;              statistics including min, max, average, and category counts.
;              The program loops until the user chooses to exit.
;              Extra Credit: User specifies number of readings (1-20) and average
;              is displayed as a decimal number rounded to nearest .01

INCLUDE Irvine32.inc

; Temperature range constants
LO_LIMIT = -30
HI_LIMIT = 50
MIN_READINGS = 1
MAX_READINGS = 20

; Category boundary constants
FREEZE_PT = 0
COOL_MAX = 15
WARM_MAX = 30

.data
; Introduction and identification strings
intro1          BYTE    "Welcome to the Temperature Tool by Samuel Baird", 0
ec1Notice       BYTE    "**EC: User can specify number of temperature readings to enter", 0
ec2Notice       BYTE    "**EC: The average is calculated and displayed as a decimal-point number, rounded to the nearest .01", 0
intro2          BYTE    "Please enter daily temperature readings, in celsius, in the specified range. We will display", 0
intro3          BYTE    "statistics of the input values including the minimum, maximum, and average values, and provide a", 0
intro4          BYTE    "count of Cold (Less than 0 C), Cool (0-15 C), Warm (16-30 C), and Hot (more than 30 C) days.", 0
askName         BYTE    "What is your name? ", 0
hello           BYTE    "Hello there, ", 0

; Extra Credit prompts
askCount        BYTE    "How many temperature readings would you like to enter (1-20)? ", 0
countError      BYTE    "Please enter a number between 1 and 20.", 0

; Input prompts
rangeInfo       BYTE    "Please enter temperature readings in the range [-30, 50] Celsius.", 0
dailyPrompt     BYTE    "Daily Temperature: ", 0
badInput        BYTE    "That temperature is out of range! Please try again.", 0

; Results section strings
statsIntro      BYTE    "Thanks! Let's work some stats:", 0
showMax         BYTE    "The maximum valid temp reading was ", 0
showMin         BYTE    "The minimum valid temp reading was ", 0
showAverage     BYTE    "The average temp reading was ", 0
showDecAvg      BYTE    "The average temp reading (decimal) was ", 0
degreeLabel     BYTE    " degrees Celsius.", 0
dotChar         BYTE    ".", 0

; Category count labels
coldLabel       BYTE    "Number of Cold days: ", 0
coolLabel       BYTE    "Number of Cool days: ", 0
warmLabel       BYTE    "Number of Warm days: ", 0
hotLabel        BYTE    "Number of Hot days: ", 0

; Continue/Exit prompts
askContinue     BYTE    "Would you like to enter another set of temperatures? (1=Yes, 0=No): ", 0
goodbye         BYTE    "Farewell, ", 0

; User data storage
userName        BYTE    40 DUP(0)

; Temperature data variables
tempInput       SDWORD  ?
maxValue        SDWORD  ?
minValue        SDWORD  ?
runningTotal    SDWORD  0
avgValue        SDWORD  ?
numReadings     DWORD   ?

; Extra Credit #2 variables
avgWholePart    SDWORD  ?
avgFracPart     DWORD   ?

; Category counters
coldDays        DWORD   0
coolDays        DWORD   0
warmDays        DWORD   0
hotDays         DWORD   0
inputCounter    DWORD   0

; Loop control
continueFlag    DWORD   ?

.code
main PROC

; ==================================================================================
; INTRODUCTION SECTION (Only shown once)
; Display title, extra credit notices, get username, show instructions
; ==================================================================================

    ; Show program title
    mov     edx, OFFSET intro1
    call    WriteString
    call    CrLf
    
    ; Display Extra Credit notices
    mov     edx, OFFSET ec1Notice
    call    WriteString
    call    CrLf
    mov     edx, OFFSET ec2Notice
    call    WriteString
    call    CrLf
    call    CrLf

    ; Display full instructions
    mov     edx, OFFSET intro2
    call    WriteString
    call    CrLf
    mov     edx, OFFSET intro3
    call    WriteString
    call    CrLf
    mov     edx, OFFSET intro4
    call    WriteString
    call    CrLf
    
    ; Get user's name
    mov     edx, OFFSET askName
    call    WriteString
    mov     edx, OFFSET userName
    mov     ecx, 40
    call    ReadString

    ; Greet the user
    mov     edx, OFFSET hello
    call    WriteString
    mov     edx, OFFSET userName
    call    WriteString
    call    CrLf
    call    CrLf

; ==================================================================================
; MAIN PROGRAM LOOP - Start new session
; ==================================================================================

StartNewSession:
    ; Reset all counters and accumulators
    mov     runningTotal, 0
    mov     coldDays, 0
    mov     coolDays, 0
    mov     warmDays, 0
    mov     hotDays, 0
    mov     inputCounter, 0

; ==================================================================================
; EXTRA CREDIT #1: Get number of readings from user
; ==================================================================================

GetReadingCount:
    mov     edx, OFFSET askCount
    call    WriteString
    call    ReadInt
    mov     numReadings, eax
    
    ; Validate range [1, 20]
    cmp     eax, MIN_READINGS
    jl      BadCount
    cmp     eax, MAX_READINGS
    jg      BadCount
    jmp     ShowRangeInfo

BadCount:
    mov     edx, OFFSET countError
    call    WriteString
    call    CrLf
    jmp     GetReadingCount

ShowRangeInfo:
    call    CrLf
    mov     edx, OFFSET rangeInfo
    call    WriteString
    call    CrLf

; ==================================================================================
; DATA COLLECTION LOOP
; Collect valid temperature readings with validation
; ==================================================================================

GetNextTemp:
    ; Check if we have collected all required readings
    mov     eax, inputCounter
    cmp     eax, numReadings
    je      ComputeAverage

    ; Prompt and read temperature
    mov     edx, OFFSET dailyPrompt
    call    WriteString
    call    ReadInt
    mov     tempInput, eax

    ; Validate lower bound
    cmp     eax, LO_LIMIT
    jl      InvalidTemp
    
    ; Validate upper bound
    cmp     eax, HI_LIMIT
    jg      InvalidTemp

    ; Valid temperature - continue processing
    jmp     ProcessTemp

InvalidTemp:
    ; Show error and loop back
    mov     edx, OFFSET badInput
    call    WriteString
    call    CrLf
    jmp     GetNextTemp

ProcessTemp:
    ; Add to running total
    mov     eax, tempInput
    add     runningTotal, eax

    ; Initialize min/max on first valid input
    mov     eax, inputCounter
    cmp     eax, 0
    jne     UpdateMinMax
    
    mov     eax, tempInput
    mov     maxValue, eax
    mov     minValue, eax
    jmp     ClassifyTemp

UpdateMinMax:
    ; Check for new maximum
    mov     eax, tempInput
    cmp     eax, maxValue
    jle     CheckMinimum
    mov     maxValue, eax

CheckMinimum:
    ; Check for new minimum
    mov     eax, tempInput
    cmp     eax, minValue
    jge     ClassifyTemp
    mov     minValue, eax

; ==================================================================================
; TEMPERATURE CLASSIFICATION
; Categorize temperature and update appropriate counter
; ==================================================================================

ClassifyTemp:
    mov     eax, tempInput
    
    ; Test for Cold (< 0)
    cmp     eax, FREEZE_PT
    jl      AddCold
    
    ; Test for Cool (0 to 15)
    cmp     eax, COOL_MAX
    jle     AddCool
    
    ; Test for Warm (16 to 30)
    cmp     eax, WARM_MAX
    jle     AddWarm
    
    ; Must be Hot (> 30)
    inc     hotDays
    jmp     NextReading

AddCold:
    inc     coldDays
    jmp     NextReading

AddCool:
    inc     coolDays
    jmp     NextReading

AddWarm:
    inc     warmDays

NextReading:
    inc     inputCounter
    jmp     GetNextTemp

; ==================================================================================
; AVERAGE CALCULATION
; Compute rounded integer average and decimal average (EC #2)
; ==================================================================================

ComputeAverage:
    mov     eax, runningTotal
    cdq
    idiv    numReadings
    
    ; Save quotient and remainder
    mov     avgWholePart, eax
    push    edx                     ; Save remainder for decimal calculation
    
    ; Round to nearest integer for integer average
    mov     ecx, edx                ; ecx = remainder
    mov     ebx, numReadings
    shr     ebx, 1                  ; ebx = numReadings / 2
    
    ; Check if sum is negative or positive
    cmp     runningTotal, 0
    jl      NegativeRounding

PositiveRounding:
    ; Positive: round up if remainder >= half
    cmp     ecx, ebx
    jl      StoreIntAverage
    inc     eax
    jmp     StoreIntAverage

NegativeRounding:
    ; Negative: round toward right on number line
    neg     ecx
    cmp     ecx, ebx
    jle     StoreIntAverage
    inc     eax

StoreIntAverage:
    mov     avgValue, eax

; ==================================================================================
; EXTRA CREDIT #2: Calculate decimal average to .01 precision
; Without using FPU - multiply remainder by 100 and divide by numReadings
; ==================================================================================

    pop     edx                     ; Restore remainder
    
    ; Handle negative remainders
    mov     eax, edx
    test    eax, eax
    jns     CalcFraction
    neg     eax

CalcFraction:
    ; Calculate fraction: (abs(remainder) * 100) / numReadings
    mov     ebx, 100
    imul    ebx                     ; eax = abs(remainder) * 100
    xor     edx, edx                ; Clear edx for division
    div     numReadings             ; eax = fraction, edx = remainder
    
    ; Round the fraction to nearest .01
    mov     ecx, numReadings
    shr     ecx, 1                  ; ecx = numReadings / 2
    cmp     edx, ecx
    jl      CheckFractionOverflow
    inc     eax                     ; Round up

CheckFractionOverflow:
    ; If fraction >= 100, carry to whole part
    cmp     eax, 100
    jl      StoreFraction
    xor     eax, eax                ; Reset fraction to 0
    inc     avgWholePart            ; Add 1 to whole part

StoreFraction:
    mov     avgFracPart, eax

; ==================================================================================
; DISPLAY RESULTS
; Show all statistics and category counts
; ==================================================================================

    call    CrLf
    mov     edx, OFFSET statsIntro
    call    WriteString
    call    CrLf

    ; Display maximum
    mov     edx, OFFSET showMax
    call    WriteString
    mov     eax, maxValue
    call    WriteInt
    mov     edx, OFFSET degreeLabel
    call    WriteString
    call    CrLf

    ; Display minimum
    mov     edx, OFFSET showMin
    call    WriteString
    mov     eax, minValue
    call    WriteInt
    mov     edx, OFFSET degreeLabel
    call    WriteString
    call    CrLf

    ; Display integer average
    mov     edx, OFFSET showAverage
    call    WriteString
    mov     eax, avgValue
    call    WriteInt
    mov     edx, OFFSET degreeLabel
    call    WriteString
    call    CrLf

    ; Display decimal average (EC #2)
    mov     edx, OFFSET showDecAvg
    call    WriteString
    
    ; Display whole part with sign
    mov     eax, avgWholePart
    call    WriteInt
    
    ; Display decimal point
    mov     edx, OFFSET dotChar
    call    WriteString
    
    ; Display fractional part with leading zero if needed
    mov     eax, avgFracPart
    cmp     eax, 10
    jge     PrintFraction
    push    eax
    mov     al, '0'
    call    WriteChar
    pop     eax

PrintFraction:
    call    WriteDec
    mov     edx, OFFSET degreeLabel
    call    WriteString
    call    CrLf

    ; Show Cold count
    mov     edx, OFFSET coldLabel
    call    WriteString
    mov     eax, coldDays
    call    WriteDec
    call    CrLf

    ; Show Cool count
    mov     edx, OFFSET coolLabel
    call    WriteString
    mov     eax, coolDays
    call    WriteDec
    call    CrLf

    ; Show Warm count
    mov     edx, OFFSET warmLabel
    call    WriteString
    mov     eax, warmDays
    call    WriteDec
    call    CrLf

    ; Show Hot count
    mov     edx, OFFSET hotLabel
    call    WriteString
    mov     eax, hotDays
    call    WriteDec
    call    CrLf
    call    CrLf

; ==================================================================================
; ASK TO CONTINUE OR EXIT
; ==================================================================================

    mov     edx, OFFSET askContinue
    call    WriteString
    call    ReadInt
    mov     continueFlag, eax
    
    cmp     eax, 1
    je      ContinueProgram
    jmp     ExitProgram

ContinueProgram:
    call    CrLf
    call    CrLf
    jmp     StartNewSession

; ==================================================================================
; PROGRAM EXIT
; Display farewell with username
; ==================================================================================

ExitProgram:
    call    CrLf
    mov     edx, OFFSET goodbye
    call    WriteString
    mov     edx, OFFSET userName
    call    WriteString
    call    CrLf

    Invoke ExitProcess, 0
main ENDP

END main
