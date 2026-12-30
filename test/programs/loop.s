# Calculate sum of first 8000 natural numbers (32004000)
# Init
addi x20, x0, 1 # i
xor x21, x21, x21 # sum
li x22, 8000 # Limit (NOTE: pseudoinstruction, expands to lui and addi)

sum_loop:
    bgt x20, x22, sum_loop_end # while i <= 100
    add x21, x21, x20 # s += i
    addi x20, x20, 1 # i++
    j sum_loop # continue

sum_loop_end:

ebreak
end:
j end