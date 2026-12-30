addi x1, x0, 0 # reset to 0
addi x1, x1, 0x123

# Shifts
addi x2, x0, 874
slli x2, x2, 4 # Now stores 13984

addi x3, x0, 0
# Different source and dest
srli x3, x2, 8 # Should be 13984 >> 8 = 54

# lui
lui x4, 0b00100100011101110100

# Subtraction
addi x5, x0, 53
addi x5, x5, -42 # 11

# More shifts

addi x6, x0, -874
slli x6, x6, 4 # Now stores -13984

addi x7, x0, -874
srai x7, x7, 1 # Now stores -437

ebreak
end:
j end