# Output regs

addi x1, x0, 5 
addi x2, x0, 12 

# Comparison regs
addi x8, x0, 19 
addi x9, x0, 19
beq x8, x9, skip1 # Should be taken

addi x1, x0, 10

skip1:
# x1 should still be 5

addi x8, x0, 123
addi x9, x0, 789
beq x8, x9, fail # Should not be taken

sll x2, x2, 1 # Now 24

jal x0, pass

fail:
addi x2, x0, 50

pass:
# x2 should still be 24