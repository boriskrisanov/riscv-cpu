# === BEQ ===

    # Output regs
    addi x1, x0, 5 
    addi x2, x0, 24

    # Comparison regs
    addi x8, x0, 19 
    addi x9, x0, 19
    beq x8, x9, skip_beq # Should be taken

    addi x1, x0, 10

    skip_beq:
    # x1 should still be 5

    addi x8, x0, 123
    addi x9, x0, 789
    beq x8, x9, fail_beq # Should not be taken

    jal x0, pass_beq

    fail_beq:
    addi x2, x0, 50

    pass_beq:
    # x2 should still be 24

# === BNE ===
    addi x8, x0, 25 
    addi x9, x0, 31
    bne x8, x9, skip_bne # Should be taken

    addi x1, x0, 10
    addi x2, x0, 43

    skip_bne:
    # x1 should still be 5, x2 24

    addi x8, x0, 789
    addi x9, x0, 789
    bne x8, x9, fail_bne # Should not be taken

    jal x0, pass_bne

    fail_bne:
    addi x2, x0, 50

    pass_bne:
    # x2 should still be 24

# TODO: More tests

sw x1, 1024(x0)
end:
j end