# A program of ours: unsigned comparison between registers (sltu) and with a constant (sltiu). In the 45 programs of
# PicoRV32 sltu is never there and sltiu only once. Same shape and same macros as tests/slt.S; counted apart from the 45.
#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV32U
RVTEST_CODE_BEGIN

  TEST_RR_OP( 2,  sltu, 0, 0x00000000, 0x00000000 );
  TEST_RR_OP( 3,  sltu, 0, 0x00000001, 0x00000001 );
  TEST_RR_OP( 4,  sltu, 1, 0x00000003, 0x00000007 );
  TEST_RR_OP( 5,  sltu, 0, 0x00000007, 0x00000003 );
  # with sign the result would be the opposite
  TEST_RR_OP( 6,  sltu, 1, 0x00000000, 0xffff8000 );
  TEST_RR_OP( 7,  sltu, 0, 0x80000000, 0x00000000 );
  TEST_RR_OP( 8,  sltu, 1, 0x7fffffff, 0x80000000 );
  TEST_RR_OP( 9,  sltu, 0, 0xffffffff, 0x00000001 );
  # same sign, close to each other
  TEST_RR_OP( 10, sltu, 1, 0x80000000, 0xffff8000 );
  TEST_RR_OP( 11, sltu, 1, 0xfffffffe, 0xffffffff );
  TEST_RR_OP( 12, sltu, 0, 0xffffffff, 0xfffffffe );
  TEST_RR_OP( 13, sltu, 1, 0x0000ffff, 0x00010000 );
  TEST_RR_OP( 14, sltu, 0, 0x00010000, 0x0000ffff );

  # destination equal to a source, value just written, x0
  TEST_RR_SRC1_EQ_DEST( 15, sltu, 0, 14, 13 );
  TEST_RR_SRC2_EQ_DEST( 16, sltu, 1, 11, 13 );
  TEST_RR_SRC12_EQ_DEST( 17, sltu, 0, 13 );
  TEST_RR_DEST_BYPASS( 18, 0, sltu, 1, 11, 13 );
  TEST_RR_ZEROSRC1( 19, sltu, 1, -1 );
  TEST_RR_ZEROSRC2( 20, sltu, 0, -1 );
  TEST_RR_ZERODEST( 21, sltu, 16, 30 );

  # sltiu: the 12-bit constant is sign-extended and then compared without sign
  TEST_IMM_OP( 22, sltiu, 0, 0x00000000, 0x000 );
  TEST_IMM_OP( 23, sltiu, 1, 0x00000003, 0x007 );
  TEST_IMM_OP( 24, sltiu, 1, 0x00000000, -1 );
  TEST_IMM_OP( 25, sltiu, 0, 0xffffffff, -1 );
  TEST_IMM_OP( 26, sltiu, 1, 0x7fffffff, -2048 );
  TEST_IMM_OP( 27, sltiu, 0, 0xffffffff, 0x7ff );

  TEST_PASSFAIL

RVTEST_CODE_END

  .data
RVTEST_DATA_BEGIN

  TEST_DATA

RVTEST_DATA_END
