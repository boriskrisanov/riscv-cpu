.equ OFFSET, 128

lw x1, OFFSET(x0)

.org OFFSET
/* offset+0 */ .word 1234