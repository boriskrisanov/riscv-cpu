"""
Generates random test programs and their expected output state
"""

import random

rng = random.Random(0)

class Program:
    regs = []

    def reg_read(self, r):
        return self.regs[r] & 0xFFFFFFFF

    def reg_write(self, r, val):
        self.regs[r] = (val & 0xFFFFFFFF)

    def op_add(self, rd, rs1, rs2):
        self.reg_write(rd, self.reg_read(rs1) + self.reg_read(rs2))


def gen_test_program():
    pass