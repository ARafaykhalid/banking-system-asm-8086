.model small
.stack 100h

MAXLEN EQU 31

.data
    ; Main menu
    title1      db '==============================',13,10,'$'
    title2      db '      SIMPLE BANK SYSTEM      ',13,10,'$'
    title3      db '==============================',13,10,'$'

    opmsg1      db '1. Create New Account',13,10,'$'
    opmsg2      db '2. Print Account Details',13,10,'$'
    opmsg3      db '3. Withdraw Money',13,10,'$'
    opmsg4      db '4. Deposit Money',13,10,'$'
    opmsg5      db '5. Reset Account',13,10,'$'
    opmsg6      db '6. Modify Account Details',13,10,'$'
    opmsg0      db '0. Exit',13,10,'$'
    imsg        db 13,10,'What Do You Want To Do? : $'

    continueMsg  db 13,10,'Press Enter To Return To Main Menu$'
    noAcctMsg    db 'Account NOT created ...$'
    pinMsg       db 'Enter PIN: $'
    wrongPinMsg  db 13,10,'Wrong PIN!$'
    invalidMsg   db 13,10,'Invalid Choice!$'

    ; Create account
    createTitle  db 13,10,'--- Create New Account ---',13,10,'$'
    namePrompt   db '1. Enter Account Name: $'
    pinPrompt    db 13,10,'2. Enter Account Pin: $'
    createdMsg   db 13,10,'Successfully Created New Account!$'

    ; Details
    detailsTitle db 13,10,'--- Account Details ---',13,10,'$'
    nameLabel    db 'Account Name: $'
    pinLabel     db 'Currently Saved Account PIN: $'
    moneyLabel   db 'Total Money Left: $'
    noMoneyMsg   db 'You Have No Money$'

    ; Withdraw / Deposit
    wdTitle      db 13,10,'--- Withdraw Money ---',13,10,'$'
    dpTitle      db 13,10,'--- Deposit Money ---',13,10,'$'
    amount1      db '1. Php 1000',13,10,'$'
    amount2      db '2. Php 2000',13,10,'$'
    amount3      db '3. Php 5000',13,10,'$'
    amount4      db '4. Php 10000',13,10,'$'
    amountPrompt db 'Enter Code: $'
    tooMuchMsg   db 13,10,'You Are Withdrawing Too MUCH !$'
    wdOkMsg      db 13,10,'Money Withdrawn Successfully$'
    dpOkMsg      db 13,10,'Money Deposited Successfully$'

    ; Reset
    resetMsg     db 13,10,'Account Has Been Reset Successfully$'

    ; Modify
    modifyTitle  db 13,10,'--- Modify Account Details ---',13,10,'$'
    oldNameMsg   db 'Old Account Name: $'
    oldPinMsg    db 'Old Account Pin: $'
    newNameMsg   db 13,10,'1. New Account Name: $'
    newPinMsg    db 13,10,'2. New Account Pin: $'
    modifiedMsg  db 13,10,'Account Details Successfully Changed !$'

    exitMsg      db 13,10,'Bye!$'

    ; Account storage
    accountCreated db 0
    nameLen        db 0
    pinLen         db 0
    totalAmount    dw 0

    accountName    db 32 dup('$')
    accountPIN     db 32 dup('$')

    ; Input buffers
    nameBuffer     db MAXLEN
                   db 0
                   db MAXLEN dup(0)

    pinInput       db 32 dup(0)
    pinInputLen    db 0

    amountChoice   db 0

.code

printStr macro str
    lea dx, str
    mov ah, 09h
    int 21h
endm

main proc
    mov ax, @data
    mov ds, ax
    mov es, ax

mainLoop:
    call clearScreen
    call displayMenu
    call getMenuChoice

    cmp al, '0'
    je exitProgram

    cmp al, '1'
    je optionCreate

    cmp al, '2'
    je optionDetails

    cmp al, '3'
    je optionWithdraw

    cmp al, '4'
    je optionDeposit

    cmp al, '5'
    je optionReset

    cmp al, '6'
    je optionModify

    jmp mainLoop

exitProgram:
    call clearScreen
    printStr exitMsg
    mov ax, 4C00h
    int 21h
main endp

; ---------------------------------------------------------
; Utilities
; ---------------------------------------------------------
clearScreen proc near
    mov ax, 0600h
    mov bh, 07h
    mov cx, 0000h
    mov dx, 184Fh
    int 10h

    mov ah, 02h
    mov bh, 0
    mov dh, 0
    mov dl, 0
    int 10h
    ret
clearScreen endp

newLine proc near
    mov ah, 02h
    mov dl, 13
    int 21h
    mov dl, 10
    int 21h
    ret
newLine endp

pressEnter proc near
waitEnter:
    mov ah, 07h
    int 21h
    cmp al, 13
    jne waitEnter
    ret
pressEnter endp

displayMenu proc near
    printStr title1
    printStr title2
    printStr title3
    printStr opmsg1
    printStr opmsg2
    printStr opmsg3
    printStr opmsg4
    printStr opmsg5
    printStr opmsg6
    printStr opmsg0
    ret
displayMenu endp

getMenuChoice proc near
    printStr imsg
    mov ah, 01h
    int 21h
    ret
getMenuChoice endp

printNumber proc near
    push ax
    push bx
    push cx
    push dx

    cmp ax, 0
    jne convert

    mov dl, '0'
    mov ah, 02h
    int 21h
    jmp done

convert:
    xor cx, cx
    mov bx, 10

convertLoop:
    xor dx, dx
    div bx
    push dx
    inc cx
    cmp ax, 0
    jne convertLoop

printLoop:
    pop dx
    add dl, '0'
    mov ah, 02h
    int 21h
    loop printLoop

done:
    pop dx
    pop cx
    pop bx
    pop ax
    ret
printNumber endp

checkAccount proc near
    cmp byte ptr [accountCreated], 1
    je ok

    call clearScreen
    printStr noAcctMsg
    call pressEnter
    stc
    ret

ok:
    clc
    ret
checkAccount endp

readName proc near
    mov ah, 0Ah
    lea dx, nameBuffer
    int 21h

    mov cl, [nameBuffer + 1]
    xor ch, ch

    lea si, [nameBuffer + 2]
    lea di, [accountName]
    rep movsb

    mov byte ptr [di], '$'
    mov [nameLen], cl
    ret
readName endp

readPinHidden proc near
    xor cx, cx
    lea di, [pinInput]

pinLoop:
    mov ah, 07h
    int 21h

    cmp al, 13
    je donePin

    cmp al, 8
    je backspacePin

    cmp cl, 31
    jae pinLoop

    mov [di], al
    inc di
    inc cl

    mov dl, '*'
    mov ah, 02h
    int 21h
    jmp pinLoop

backspacePin:
    cmp cl, 0
    je pinLoop

    dec di
    dec cl

    mov dl, 8
    mov ah, 02h
    int 21h
    mov dl, ' '
    int 21h
    mov dl, 8
    int 21h
    jmp pinLoop

donePin:
    mov byte ptr [di], '$'
    mov [pinInputLen], cl
    ret
readPinHidden endp

storePin proc near
    mov cl, [pinInputLen]
    xor ch, ch

    lea si, [pinInput]
    lea di, [accountPIN]
    rep movsb

    mov byte ptr [di], '$'
    mov [pinLen], cl
    ret
storePin endp

verifyPin proc near
    call clearScreen
    printStr pinMsg
    call readPinHidden

    mov al, [pinInputLen]
    cmp al, [pinLen]
    jne badPin

    cmp al, 0
    je goodPin

    xor cx, cx
    mov cl, al
    lea si, [pinInput]
    lea di, [accountPIN]

compareLoop:
    mov al, [si]
    cmp al, [di]
    jne badPin
    inc si
    inc di
    loop compareLoop

goodPin:
    clc
    ret

badPin:
    call clearScreen
    printStr wrongPinMsg
    call pressEnter
    stc
    ret
verifyPin endp

waitForAmount proc near
    call newLine
    printStr amountPrompt
    mov ah, 01h
    int 21h
    mov [amountChoice], al
    ret
waitForAmount endp

; ---------------------------------------------------------
; Option 1 - Create Account
; ---------------------------------------------------------
optionCreate proc near
    call clearScreen
    printStr createTitle

    printStr namePrompt
    call readName

    printStr pinPrompt
    call readPinHidden
    call storePin

    mov byte ptr [accountCreated], 1
    mov word ptr [totalAmount], 0

    call clearScreen
    printStr createdMsg
    call pressEnter
    ret
optionCreate endp

; ---------------------------------------------------------
; Option 2 - Print Details
; ---------------------------------------------------------
optionDetails proc near
    call checkAccount
    jc mainDone

    call verifyPin
    jc mainDone

    call clearScreen
    printStr detailsTitle

    printStr nameLabel
    printStr accountName
    call newLine

    printStr pinLabel
    printStr accountPIN
    call newLine

    printStr moneyLabel
    mov ax, [totalAmount]
    cmp ax, 0
    je noMoney
    call printNumber
    call newLine
    call pressEnter
    ret

noMoney:
    printStr noMoneyMsg
    call newLine
    call pressEnter
    ret

mainDone:
    ret
optionDetails endp

; ---------------------------------------------------------
; Option 3 - Withdraw
; ---------------------------------------------------------
optionWithdraw proc near
    call checkAccount
    jc mainDoneW

    call verifyPin
    jc mainDoneW

    call clearScreen
    printStr wdTitle
    printStr amount1
    printStr amount2
    printStr amount3
    printStr amount4
    call waitForAmount

    mov al, [amountChoice]
    cmp al, '1'
    je w1000
    cmp al, '2'
    je w2000
    cmp al, '3'
    je w5000
    cmp al, '4'
    je w10000

    call clearScreen
    printStr invalidMsg
    call pressEnter
    ret

w1000:
    mov ax, [totalAmount]
    cmp ax, 1000
    jb tooMuch
    sub word ptr [totalAmount], 1000
    jmp wdSuccess

w2000:
    mov ax, [totalAmount]
    cmp ax, 2000
    jb tooMuch
    sub word ptr [totalAmount], 2000
    jmp wdSuccess

w5000:
    mov ax, [totalAmount]
    cmp ax, 5000
    jb tooMuch
    sub word ptr [totalAmount], 5000
    jmp wdSuccess

w10000:
    mov ax, [totalAmount]
    cmp ax, 10000
    jb tooMuch
    sub word ptr [totalAmount], 10000
    jmp wdSuccess

tooMuch:
    call clearScreen
    printStr tooMuchMsg
    call pressEnter
    ret

wdSuccess:
    call clearScreen
    printStr wdOkMsg
    call pressEnter
    ret

mainDoneW:
    ret
optionWithdraw endp

; ---------------------------------------------------------
; Option 4 - Deposit
; ---------------------------------------------------------
optionDeposit proc near
    call checkAccount
    jc mainDoneD

    call verifyPin
    jc mainDoneD

    call clearScreen
    printStr dpTitle
    printStr amount1
    printStr amount2
    printStr amount3
    printStr amount4
    call waitForAmount

    mov al, [amountChoice]
    cmp al, '1'
    je d1000
    cmp al, '2'
    je d2000
    cmp al, '3'
    je d5000
    cmp al, '4'
    je d10000

    call clearScreen
    printStr invalidMsg
    call pressEnter
    ret

d1000:
    add word ptr [totalAmount], 1000
    jmp dpSuccess

d2000:
    add word ptr [totalAmount], 2000
    jmp dpSuccess

d5000:
    add word ptr [totalAmount], 5000
    jmp dpSuccess

d10000:
    add word ptr [totalAmount], 10000
    jmp dpSuccess

dpSuccess:
    call clearScreen
    printStr dpOkMsg
    call pressEnter
    ret

mainDoneD:
    ret
optionDeposit endp

; ---------------------------------------------------------
; Option 5 - Reset
; ---------------------------------------------------------
optionReset proc near
    call checkAccount
    jc mainDoneR

    call verifyPin
    jc mainDoneR

    mov byte ptr [accountCreated], 0
    mov byte ptr [nameLen], 0
    mov byte ptr [pinLen], 0
    mov word ptr [totalAmount], 0

    mov byte ptr [accountName], '$'
    mov byte ptr [accountPIN], '$'

    call clearScreen
    printStr resetMsg
    call pressEnter
    ret

mainDoneR:
    ret
optionReset endp

; ---------------------------------------------------------
; Option 6 - Modify
; ---------------------------------------------------------
optionModify proc near
    call checkAccount
    jc mainDoneM

    call verifyPin
    jc mainDoneM

    call clearScreen
    printStr modifyTitle

    printStr oldNameMsg
    printStr accountName
    call newLine

    printStr oldPinMsg
    printStr accountPIN
    call newLine

    printStr newNameMsg
    call readName

    printStr newPinMsg
    call readPinHidden
    call storePin

    call clearScreen
    printStr modifiedMsg
    call pressEnter
    ret

mainDoneM:
    ret
optionModify endp

end main