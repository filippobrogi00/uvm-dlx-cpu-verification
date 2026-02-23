L1:
addi r1, r1, #1
nop
nop
nop
nop
nop		; r1 written back
j L1
ori r2, r1, #4
andi r3, r1, #4
xori r4, r1, #4
ori r5, r1, #4
andi r6, r1, #4
xori r7, r1, #4


j L1
ori r1, r1, 1
ori r2, r2, 2
ori r3, r3, 3
ori r4, r4, 4
ori r5, r5, 5