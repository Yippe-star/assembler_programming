# Assignment 1: Numeric Data Inspector

## A. Project Overview
This assignment was about learning the basics of x86-64 assembly, like how data is stored in memory, how registers work and how the CPU does math.
My program (`numeric_inspector.asm`) shows how different sizes of data (byte, word, dword, qword) are stored in memory, and does arithmetic using registers.
It declares the variables, loads them into registers with `mov` and `movzx`, stores them back into memory, and then does add, sub, imul, div and one signed addition. The program doesn't print anything, so I checked all the results in the SASM debugger.

## B. Environment and Program Structure
I used SASM on Windows with the NASM assembler in x64 mode (Intel syntax).

The program has three sections:
- `.data` has the variables that already have values, like `byte_value db 0x2A`. I also put `MULTIPLIER equ 3` there, but it's a constant so it doesn't actually take memory, NASM just replaces the name with 3.
- `.bss` is empty memory I reserved with `resq` for stuff that gets filled later, like the stored copies and the results.
- `.text` is where the code is.

`main:` is the label where the program starts, and `global main` makes it visible so the system knows where to start running.

Variables are in memory (RAM), but the CPU can only do math in registers, which are inside the CPU. So basically everything in my program goes: load into a register, do the operation, store it back into memory.

## C. Data Representation

### 1. Binary, decimal and hexadecimal
Decimal uses digits 0–9, binary only 0 and 1, and hex uses 0–9 plus A–F (A is 10, F is 15).
The computer stores everything in binary because in hardware every bit is just one of two voltage levels.
Binary gets really long and hard to read though, so we use hex instead. One hex digit is always 4 bits, so it's a shorter way to write binary and easy to convert.

### 2. 42 in binary and hex
42 = 2 × 16 + 10, and 10 is A, so 42 is **0x2A**.
In binary it's **101010** (0010 1010 as a full byte). You can check it by splitting the binary into groups of 4: 0010 is 2 and 1010 is A.
It's actually the same as `byte_value` in my program, and in the debugger it showed up as `0x2a` in rsi and 42 in `stored_byte`.

### 3. Bits in each size
A byte is 8 bits, a word is 16, a doubleword is 32 and a quadword is 64. In NASM they're declared with `db`, `dw`, `dd` and `dq` (1, 2, 4 and 8 bytes).

### 4. Signed vs unsigned
Signed numbers can be negative or positive, unsigned can only be 0 or positive. The bits are the same, it just depends on how you read them.
In a signed number the leftmost bit is the sign: 0 is positive and 1 is negative. In hex that means if the number starts with 0–7 it's positive and 8–F is negative.
For one byte, unsigned goes from 0 to 255 and signed goes from -128 to 127. For example `0xDB` is 219 unsigned but -37 signed.

### 5. Two's complement
To get a negative number you take the positive one, invert all the bits and add 1.
For -37 from my program: 37 is `0x25` (0010 0101), inverted it's `0xDA` (1101 1010), and +1 gives **`0xDB`** (1101 1011). In 64 bits the front is all Fs, so it's `0xFFFFFFFFFFFFFFDB`.
The nice thing is that add and sub work the same with negative numbers. In my program -37 + 8 gave `0xFFFFFFFFFFFFFFE3`, which is -29, and that's what showed up in r10.

### 6. Little-endian
x86-64 stores the lowest byte first in memory. So `qword_value` (`0x1122334455667788`) is stored as:

`88 77 66 55 44 33 22 11`

It looks backwards in memory but when you load it into a register (r9 in my program) it's normal again.
I think the reason it's useful is that the low byte is always at the start address, so you can read the same variable as 1, 2, 4 or 8 bytes and always get the lower part. I actually saw this by accident, the memory window was only showing 4 bytes of `stored_qword` and it showed `0x55667788`, which is the lower half. Also adding starts from the lowest byte since that's where the carry starts, and x86 kept this order from older Intel chips.

### 7. Register vs memory
Registers are inside the CPU and memory is in RAM. Registers are way faster because the CPU doesn't have to go through the bus to get to RAM, memory takes at least a clock cycle and a register takes almost nothing.
There are only a few registers and you use them by name (rax, rbx...), memory has tons of locations and you use them by address, like `[first_number]`.
Also you can't use two memory locations in one instruction, so to copy one variable to another I had to go through a register, like `mov rax, [first_number]` and then `mov [stored_first], rax`.

### 8. MOVZX into a 64-bit register
movzx copies a smaller value (byte or word) into a bigger register and fills the rest with 0s.
In my program `movzx rsi, byte [byte_value]` puts 0x2A into rsi and `movzx rbx, word [word_value]` puts 0x1234 into rbx, and the rest of both registers is 0.
I tested why this matters before the assignment: I set a register to all Fs with `mov rax, -1`, and a normal `mov al, [...]` only changed the last byte and left the Fs, but movzx cleared them.

### 9. MOV vs MOVZX
With mov both sides have to be the same size, otherwise NASM gives an error.
movzx is for when the sizes are different, the register is bigger and the source is a byte or word, and you have to write `byte` or `word` before it.
It doesn't work for dwords though. I tried `movzx rcx, dword [...]` and got "invalid combination of opcode and operands". So for `dword_value` I used `mov ecx, [dword_value]`, because writing to a 32-bit register clears the top 32 bits of rcx anyway.

### 10. Instruction pointer and general-purpose registers
The instruction pointer (rip) holds the address of the next instruction. When I pressed F10 in the debugger rip kept moving forward to the next line. The CPU gets the instruction at that address, decodes it, runs it and then moves rip to the next one.
General-purpose registers (rax, rbx, rcx, rdx, rsi, r8–r15...) are where the work actually happens. I used them to load values, to do add, sub, imul and div, and to move results back to memory. Some instructions need specific ones, like div always uses rdx:rax and puts the quotient in rax and remainder in rdx.

## D. Implementation and Results

For loading I used movzx for the byte and word, `mov ecx` for the dword (since movzx doesn't work there), and normal mov for the qwords. Then I stored every register into its own `.bss` variable so I could compare them with the originals.

For the math:
- add and sub put the result back into the first register, so I had to load 125 into rax again before each operation.
- imul has to have a register as the destination, I couldn't multiply straight into memory.
- for div I had to clear rdx first with `xor rdx, rdx`, otherwise it divides a huge wrong number. The quotient goes into rax and the remainder into rdx.
- the signed addition is just a normal add, it works because of two's complement.

| Operation | Expected | Got |
|---|---|---|
| 125 + 8 | 133 | 133 |
| 125 - 8 | 117 | 117 |
| 125 × 8 | 1000 | 1000 |
| 125 ÷ 8 | 15, remainder 5 | 15, remainder 5 |
| -37 + 8 | -29 | -29 (`0xFFFFFFFFFFFFFFE3`) |

All the stored values matched the originals (0x2A, 0x1234, 0x12345678, 0x1122334455667788, 125 and 8).

## E. How to Assemble and Run
1. Open SASM and in Settings → Build check that it's on x64 and NASM.
2. Open `src/numeric_inspector.asm` (File → Open).
3. Press Build. The log should say it built successfully.
4. The program doesn't print anything, so put a breakpoint on the `xor rax, rax` line near the end and press F5 to debug.
5. Open Debug → Show registers and Debug → Show memory, and add the variables (`sum`, `subs`, `mult`, `divi`, `rem`, `signed_sum` and the `stored_` ones) to see the values. F10 goes through it line by line.

## F. Reflection
This assignment showed me how programs actually work at the lowest level, like how numbers are stored in binary and hex, how negative numbers work with two's complement, and how the CPU does everything through registers. The hardest part was keeping track of the data. You're limited by the registers and have to keep moving data between variables and registers, and it's easy to lose track of what's where. I mixed up rbx and rdx a few times and kept clearing the wrong one before div, and hex with negative numbers and all the Fs took me a while to get.

Compared to normal languages, in assembly you have to do every small step yourself, even a + b means load, add and store. Sizes matter everywhere and div always uses the same registers, which you don't have to think about in high-level languages. What helped me most was going through the program in the debugger and watching the registers change, writing small practice programs first, and fixing my own mistakes, because each bug showed me how something actually works.
