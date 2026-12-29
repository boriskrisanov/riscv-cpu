.equ OFFSET, 128

addi x4, x0, 1623

lw x1, OFFSET(x0)
lh x2, OFFSET+4(x0)
lb x3, OFFSET+8(x0)

sw x4, OFFSET+12(x0)

j done # TODO replace with ebreak

.org OFFSET
/* offset+0 */ .word 1234
/* offset+4 */ .half 532
.balign 4
/* offset+8 */ .byte 25
.balign 4

.skip 4

done:
