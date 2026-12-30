#define TESTNUM x31

#define RVTEST_RV32U
#define RVTEST_RV64U

#define RVTEST_CODE_BEGIN  \
    .section .text.init;   \
    .globl _start;         \
_start:                    \
    li x3, 0;

#define RVTEST_CODE_END

// 1 = pass
#define RVTEST_PASS  li TESTNUM, 1; ebreak;
#define RVTEST_FAIL  ebreak;

#define RVTEST_DATA_BEGIN  .balign 16;
#define RVTEST_DATA_END