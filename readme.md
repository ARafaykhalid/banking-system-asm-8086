SIMPLE BANK SYSTEM (8086 Assembly)

Author Details
Name: Abdul Rafay Khalid
Rollno: 24BSSW038
Course: Computer Organization and Assembly Language
Department: Software Engineering
Section: B
Instructor: Sir Sharique
Language: 8086 Assembly
Target Platform: DOS / .EXE format

Overview
This project is a menu-driven banking simulation written in 8086 assembly for DOS. It lets a user create a single account, then view details, deposit funds, withdraw funds, reset the account, and modify account details. All data is stored in memory for the duration of the program.

Main Features
- Create a new account (name and PIN).
- Print account details (name, PIN, and balance).
- Deposit fixed amounts (1000, 2000, 5000, 10000).
- Withdraw fixed amounts (1000, 2000, 5000, 10000) with balance checks.
- Reset account (clears name, PIN, and balance).
- Modify account details (name and PIN).

Program Flow
1. Program initializes data segment.
2. Main menu is displayed and user chooses an option.
3. Each option is handled by a dedicated procedure.
4. Most sensitive actions require the correct PIN.
5. User is returned to main menu after completion.

Data Section Summary
- Menu strings and messages: All prompts, titles, and status messages use DOS int 21h function 09h with '$' terminators.
- Account storage:
	- accountCreated: flag (0/1)
	- nameLen, pinLen: lengths of name and PIN
	- totalAmount: 16-bit balance
	- accountName, accountPIN: storage for name and PIN
- Input buffers:
	- nameBuffer: DOS 0Ah input buffer (length byte, count byte, data bytes)
	- pinInput, pinInputLen: temporary PIN input for verification
	- amountChoice: stores menu choice for deposit/withdraw

Core Procedures
Main control
- main: Initializes DS/ES, loops through menu, and routes to options.

Utility procedures
- clearScreen: Clears the text screen using int 10h function 06h and resets cursor.
- newLine: Prints CR/LF using int 21h function 02h.
- pressEnter: Waits for Enter (ASCII 13) using int 21h function 07h.
- displayMenu: Prints the main menu options.
- getMenuChoice: Reads a single key (int 21h function 01h).
- printNumber: Prints AX as unsigned decimal (repeated div by 10).
- checkAccount: Verifies accountCreated; prints a message and sets carry on failure.

Input helpers
- readName: Uses int 21h function 0Ah and copies to accountName.
- readPinHidden: Reads PIN with no echo (int 21h function 07h), displays '*' per char, supports backspace.
- storePin: Copies pinInput to accountPIN and saves length.
- verifyPin: Prompts for PIN and compares to saved PIN; sets carry on mismatch.
- waitForAmount: Reads amount choice key for deposit/withdraw.

Menu Option Procedures
Option 1 - Create Account (optionCreate)
- Prompts for name and PIN.
- Sets accountCreated = 1 and balance = 0.

Option 2 - Print Account Details (optionDetails)
- Requires account + correct PIN.
- Displays accountName, accountPIN, and totalAmount.
- If balance is zero, shows a special message.

Option 3 - Withdraw Money (optionWithdraw)
- Requires account + correct PIN.
- User selects a fixed amount.
- Checks balance before subtracting.
- Displays success or insufficient funds message.

Option 4 - Deposit Money (optionDeposit)
- Requires account + correct PIN.
- User selects a fixed amount.
- Adds to totalAmount and confirms success.

Option 5 - Reset Account (optionReset)
- Requires account + correct PIN.
- Clears accountCreated, nameLen, pinLen, balance, and stored strings.

Option 6 - Modify Account Details (optionModify)
- Requires account + correct PIN.
- Shows old name and PIN, then prompts for new ones.

Assembly and Run (Typical DOS Toolchain)
1. Assemble and link (example using MASM or TASM).
	 - MASM/TASM commands depend on your setup.
2. Run the generated .EXE in DOS or DOSBox.

Limitations
- Single in-memory account only; data is lost after program exit.
- PIN is stored in plain text in memory (for learning purposes).
- Fixed deposit/withdraw amounts only.
- Balance uses 16-bit unsigned integer (max 65535).

Files
- main.asm: Source code for the banking system.
