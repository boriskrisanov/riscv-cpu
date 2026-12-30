/*byte 0*/ addi x1, x0, 5
/*byte 4*/ jal x0, skip # No return address
/*byte 8*/ addi x1, x0, 10

skip:
# x1 should still be 5

# Test that return address is set
/*byte 12*/ addi x2, x0, 123
/*byte 16*/ jal x5, skip2
/*byte 20*/ addi x2, x0, 456 # <<-- return address here
skip2:
# x2 should be 123, x5 should be 5 * 4 (bytes) = 20 (bytes)

sw x1, 1024(x0)
end:
j end