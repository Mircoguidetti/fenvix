# Programma nostro: confronto senza segno fra registri (sltu) e con una costante (sltiu). Nei 45 programmi di PicoRV32
# sltu non c'è mai e sltiu una volta sola. Stessa forma e stesse macro di tests/slt.S; contato a parte dai 45.
#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV32U
RVTEST_CODE_BEGIN

  TEST_RR_OP( 2,  sltu, 0, 0x00000000, 0x00000000 );
  TEST_RR_OP( 3,  sltu, 0, 0x00000001, 0x00000001 );
  TEST_RR_OP( 4,  sltu, 1, 0x00000003, 0x00000007 );
  TEST_RR_OP( 5,  sltu, 0, 0x00000007, 0x00000003 );
  # con segno il risultato sarebbe il contrario
  TEST_RR_OP( 6,  sltu, 1, 0x00000000, 0xffff8000 );
  TEST_RR_OP( 7,  sltu, 0, 0x80000000, 0x00000000 );
  TEST_RR_OP( 8,  sltu, 1, 0x7fffffff, 0x80000000 );
  TEST_RR_OP( 9,  sltu, 0, 0xffffffff, 0x00000001 );
  # stesso segno, vicini
  TEST_RR_OP( 10, sltu, 1, 0x80000000, 0xffff8000 );
  TEST_RR_OP( 11, sltu, 1, 0xfffffffe, 0xffffffff );
  TEST_RR_OP( 12, sltu, 0, 0xffffffff, 0xfffffffe );
  TEST_RR_OP( 13, sltu, 1, 0x0000ffff, 0x00010000 );
  TEST_RR_OP( 14, sltu, 0, 0x00010000, 0x0000ffff );

  # destinazione uguale a una sorgente, valore appena scritto, x0
  TEST_RR_SRC1_EQ_DEST( 15, sltu, 0, 14, 13 );
  TEST_RR_SRC2_EQ_DEST( 16, sltu, 1, 11, 13 );
  TEST_RR_SRC12_EQ_DEST( 17, sltu, 0, 13 );
  TEST_RR_DEST_BYPASS( 18, 0, sltu, 1, 11, 13 );
  TEST_RR_ZEROSRC1( 19, sltu, 1, -1 );
  TEST_RR_ZEROSRC2( 20, sltu, 0, -1 );
  TEST_RR_ZERODEST( 21, sltu, 16, 30 );

  # sltiu: la costante a 12 bit si estende con il segno e poi si confronta senza segno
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
