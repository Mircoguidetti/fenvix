//C t20 clk=2
module t20(input clk, rst_n, input [31:0] d, input [7:0] c, input go, output logic [31:0] o, output logic [6:0] st, output logic [80-1:0] fl);
  logic [31:0] r0;
  logic [31:0] r1;
  logic [31:0] r2;
  logic [31:0] r3;
  logic [31:0] r4;
  logic [31:0] r5;
  logic [31:0] r6;
  logic [31:0] r7;
  logic [31:0] r8;
  logic [31:0] r9;
  logic [31:0] r10;
  logic [31:0] r11;
  logic [31:0] r12;
  logic [31:0] r13;
  logic [31:0] r14;
  logic [31:0] r15;
  logic [31:0] r16;
  logic [31:0] r17;
  logic [31:0] r18;
  logic [31:0] r19;
  logic [31:0] r20;
  logic [31:0] r21;
  logic [31:0] r22;
  logic [31:0] r23;
  logic [31:0] r24;
  logic [31:0] r25;
  logic [31:0] r26;
  logic [31:0] r27;
  logic [31:0] r28;
  logic [31:0] r29;
  logic [31:0] r30;
  logic [31:0] r31;
  logic [31:0] r32;
  logic [31:0] r33;
  logic [31:0] r34;
  logic [31:0] r35;
  logic [31:0] r36;
  logic [31:0] r37;
  logic [31:0] r38;
  logic [31:0] r39;
  logic [31:0] r40;
  logic [31:0] r41;
  logic [31:0] r42;
  logic [31:0] r43;
  logic [31:0] r44;
  logic [31:0] r45;
  logic [31:0] r46;
  logic [31:0] r47;
  logic [31:0] r48;
  logic [31:0] r49;
  logic [31:0] r50;
  logic [31:0] r51;
  logic [31:0] r52;
  logic [31:0] r53;
  logic [31:0] r54;
  logic [31:0] r55;
  logic [31:0] r56;
  logic [31:0] r57;
  logic [31:0] r58;
  logic [31:0] r59;
  logic [31:0] r60;
  logic [31:0] r61;
  logic [31:0] r62;
  logic [31:0] r63;
  logic [31:0] r64;
  logic [31:0] r65;
  logic [31:0] r66;
  logic [31:0] r67;
  logic [31:0] r68;
  logic [31:0] r69;
  logic [31:0] r70;
  logic [31:0] r71;
  logic [31:0] r72;
  logic [31:0] r73;
  logic [31:0] r74;
  logic [31:0] r75;
  logic [31:0] r76;
  logic [31:0] r77;
  logic [31:0] r78;
  logic [31:0] r79;
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin st <= 0; fl <= '0; r0 <= '0; r1 <= '0; r2 <= '0; r3 <= '0; r4 <= '0; r5 <= '0; r6 <= '0; r7 <= '0; r8 <= '0; r9 <= '0; r10 <= '0; r11 <= '0; r12 <= '0; r13 <= '0; r14 <= '0; r15 <= '0; r16 <= '0; r17 <= '0; r18 <= '0; r19 <= '0; r20 <= '0; r21 <= '0; r22 <= '0; r23 <= '0; r24 <= '0; r25 <= '0; r26 <= '0; r27 <= '0; r28 <= '0; r29 <= '0; r30 <= '0; r31 <= '0; r32 <= '0; r33 <= '0; r34 <= '0; r35 <= '0; r36 <= '0; r37 <= '0; r38 <= '0; r39 <= '0; r40 <= '0; r41 <= '0; r42 <= '0; r43 <= '0; r44 <= '0; r45 <= '0; r46 <= '0; r47 <= '0; r48 <= '0; r49 <= '0; r50 <= '0; r51 <= '0; r52 <= '0; r53 <= '0; r54 <= '0; r55 <= '0; r56 <= '0; r57 <= '0; r58 <= '0; r59 <= '0; r60 <= '0; r61 <= '0; r62 <= '0; r63 <= '0; r64 <= '0; r65 <= '0; r66 <= '0; r67 <= '0; r68 <= '0; r69 <= '0; r70 <= '0; r71 <= '0; r72 <= '0; r73 <= '0; r74 <= '0; r75 <= '0; r76 <= '0; r77 <= '0; r78 <= '0; r79 <= '0; end else begin
    if (go) r0 <= d; case (st)
      7'd0: begin if (c[0]) r32 <= r45 ^ d; else r67 <= r45 >> 1; if (c[5]) r6 <= r20 ^ d; else r14 <= r20 >> 1; if (c[3]) r48 <= r69 ^ d; else r13 <= r69 >> 1; r52 <= r35 + r23; if (c[7]) r17 <= r79 ^ d; else r79 <= r79 >> 1; if (c[3]) r0 <= r0 ^ d; else r26 <= r0 >> 1; if (r37 == 0) st <= 7'd25; end
      7'd1: begin r26 <= r23 + r25; r46 <= r53 + r21; r42 <= r38 + r77; if (c[7]) r39 <= r45 ^ d; else r39 <= r45 >> 1; r61 <= r60 + r22; fl[45] <= r51 > r2; if (go) st <= 7'd57; end
      7'd2: begin fl[23] <= r79 > r25; r44 <= r65 + r45; st <= 7'd99; end
      7'd3: begin if (c[6]) r47 <= r37 ^ d; else r4 <= r37 >> 1; r43[8 +: 8] <= c; r35[16 +: 8] <= c; if (c[4]) r22 <= r10 ^ d; else r19 <= r10 >> 1; if (c[6]) r6 <= r10 ^ d; else r76 <= r10 >> 1; if (c[7]) r76 <= r44 ^ d; else r32 <= r44 >> 1; if (c[5]) r7 <= r4 ^ d; else r63 <= r4 >> 1; fl[72] <= r16 > r52; if (go) st <= 7'd7; end
      7'd4: begin r53 <= r53 - 1; r58[16 +: 8] <= c; r60 <= r60 - 1; fl[22] <= r63 > r43; r34[0 +: 8] <= c; fl[75] <= r4 > r39; fl[33] <= r37 > r43; r70[24 +: 8] <= c; st <= 7'd86; end
      7'd5: begin r45[24 +: 8] <= c; r22 <= r22 - 1; r21 <= r25 + r46; r53 <= r53 - 1; r70 <= r70 - 1; r56 <= r79 + r23; r60 <= r28 + r21; fl[40] <= r23 > r61; if (r59 == 0) st <= 7'd48; end
      7'd6: begin r78[8 +: 8] <= c; r0 <= r44 + r51; r70[0 +: 8] <= c; if (c[4]) r69 <= r65 ^ d; else r43 <= r65 >> 1; if (c[5]) r53 <= r52 ^ d; else r72 <= r52 >> 1; if (c[7]) r20 <= r76 ^ d; else r48 <= r76 >> 1; r77 <= r11 + r44; st <= 7'd117; end
      7'd7: begin fl[69] <= r18 > r41; fl[28] <= r63 > r37; fl[20] <= r76 > r76; fl[32] <= r53 > r2; r36 <= r36 - 1; fl[56] <= r31 > r37; if (r1 == 0) st <= 7'd68; end
      7'd8: begin fl[35] <= r31 > r60; r34 <= r34 - 1; if (c[1]) r60 <= r66 ^ d; else r77 <= r66 >> 1; r38 <= r38 - 1; r3 <= r59 + r44; r0 <= r0 - 1; if (go) st <= 7'd54; end
      7'd9: begin fl[54] <= r76 > r73; r50[0 +: 8] <= c; r0[24 +: 8] <= c; r18 <= r18 - 1; if (c[0]) r19 <= r54 ^ d; else r74 <= r54 >> 1; fl[34] <= r10 > r8; r8 <= r51 + r62; fl[28] <= r78 > r14; if (go) st <= 7'd78; end
      7'd10: begin r52 <= r52 - 1; r13 <= r13 - 1; fl[73] <= r15 > r51; if (r11 == 0) st <= 7'd87; end
      7'd11: begin if (c[5]) r62 <= r62 ^ d; else r45 <= r62 >> 1; r37[8 +: 8] <= c; r8 <= r8 - 1; if (c[7]) r17 <= r30 ^ d; else r47 <= r30 >> 1; r16 <= r2 + r43; fl[15] <= r64 > r76; if (r59 == 0) st <= 7'd41; end
      7'd12: begin if (c[6]) r67 <= r3 ^ d; else r69 <= r3 >> 1; if (c[1]) r54 <= r28 ^ d; else r14 <= r28 >> 1; st <= 7'd79; end
      7'd13: begin fl[45] <= r30 > r37; r48[24 +: 8] <= c; fl[66] <= r4 > r75; if (c[0]) r8 <= r12 ^ d; else r4 <= r12 >> 1; r25 <= r5 + r62; if (r54 == 0) st <= 7'd38; end
      7'd14: begin if (c[7]) r54 <= r41 ^ d; else r59 <= r41 >> 1; fl[19] <= r20 > r9; if (c[1]) r19 <= r70 ^ d; else r32 <= r70 >> 1; r36[0 +: 8] <= c; fl[47] <= r40 > r7; if (c[4]) r19 <= r15 ^ d; else r41 <= r15 >> 1; if (go) st <= 7'd25; end
      7'd15: begin r3[24 +: 8] <= c; r39 <= r23 + r59; r59 <= r20 + r30; r77 <= r55 + r34; r57 <= r57 - 1; if (c[1]) r66 <= r72 ^ d; else r44 <= r72 >> 1; r62 <= r11 + r60; if (r63 == 0) st <= 7'd100; end
      7'd16: begin r6 <= r32 + r52; r4 <= r4 - 1; if (go) st <= 7'd118; end
      7'd17: begin if (c[2]) r13 <= r11 ^ d; else r69 <= r11 >> 1; fl[79] <= r2 > r56; r73[0 +: 8] <= c; r57[8 +: 8] <= c; if (go) st <= 7'd99; end
      7'd18: begin r33 <= r33 - 1; r10 <= r10 - 1; r31 <= r35 + r7; fl[25] <= r36 > r47; if (c[0]) r40 <= r48 ^ d; else r71 <= r48 >> 1; r73 <= r3 + r56; r54[8 +: 8] <= c; fl[8] <= r39 > r21; if (r41 == 0) st <= 7'd4; end
      7'd19: begin r69 <= r71 + r3; if (c[4]) r16 <= r45 ^ d; else r55 <= r45 >> 1; if (r67 == 0) st <= 7'd16; end
      7'd20: begin r25 <= r25 - 1; if (c[4]) r79 <= r20 ^ d; else r12 <= r20 >> 1; r57[16 +: 8] <= c; fl[57] <= r29 > r59; st <= 7'd119; end
      7'd21: begin if (c[0]) r68 <= r60 ^ d; else r62 <= r60 >> 1; r53 <= r53 - 1; if (c[6]) r30 <= r61 ^ d; else r45 <= r61 >> 1; if (r25 == 0) st <= 7'd105; end
      7'd22: begin r38[8 +: 8] <= c; r45[24 +: 8] <= c; r18 <= r18 + r30; if (go) st <= 7'd50; end
      7'd23: begin r36 <= r36 - 1; r79 <= r11 + r25; st <= 7'd75; end
      7'd24: begin r23 <= r23 - 1; fl[39] <= r65 > r49; r74[24 +: 8] <= c; r75[16 +: 8] <= c; r9[24 +: 8] <= c; r1 <= r35 + r30; if (r38 == 0) st <= 7'd88; end
      7'd25: begin r77 <= r77 - 1; fl[11] <= r15 > r30; r0 <= r0 - 1; if (c[1]) r41 <= r49 ^ d; else r41 <= r49 >> 1; r12 <= r12 - 1; if (c[6]) r9 <= r21 ^ d; else r9 <= r21 >> 1; if (c[6]) r8 <= r72 ^ d; else r72 <= r72 >> 1; fl[54] <= r61 > r67; if (go) st <= 7'd77; end
      7'd26: begin r23[0 +: 8] <= c; if (c[2]) r72 <= r71 ^ d; else r77 <= r71 >> 1; r41 <= r76 + r13; if (c[1]) r62 <= r17 ^ d; else r66 <= r17 >> 1; st <= 7'd49; end
      7'd27: begin if (c[0]) r78 <= r61 ^ d; else r12 <= r61 >> 1; r14 <= r14 - 1; r13 <= r13 - 1; st <= 7'd111; end
      7'd28: begin if (c[1]) r13 <= r46 ^ d; else r13 <= r46 >> 1; if (c[7]) r41 <= r47 ^ d; else r22 <= r47 >> 1; r51 <= r69 + r59; fl[76] <= r47 > r16; r43 <= r9 + r62; if (c[5]) r61 <= r45 ^ d; else r25 <= r45 >> 1; fl[37] <= r63 > r11; if (c[6]) r43 <= r8 ^ d; else r66 <= r8 >> 1; if (go) st <= 7'd34; end
      7'd29: begin fl[9] <= r18 > r34; fl[23] <= r69 > r49; r45[8 +: 8] <= c; r2 <= r2 - 1; r10 <= r6 + r27; r60 <= r60 - 1; r2 <= r2 - 1; st <= 7'd75; end
      7'd30: begin fl[27] <= r3 > r53; if (c[2]) r1 <= r21 ^ d; else r43 <= r21 >> 1; if (go) st <= 7'd47; end
      7'd31: begin fl[50] <= r53 > r24; fl[46] <= r36 > r0; if (c[0]) r9 <= r9 ^ d; else r48 <= r9 >> 1; st <= 7'd2; end
      7'd32: begin fl[63] <= r40 > r76; if (c[0]) r30 <= r9 ^ d; else r46 <= r9 >> 1; r54[16 +: 8] <= c; r27 <= r19 + r37; fl[13] <= r51 > r47; r70[8 +: 8] <= c; if (c[6]) r2 <= r69 ^ d; else r1 <= r69 >> 1; st <= 7'd90; end
      7'd33: begin r1 <= r1 - 1; r78 <= r30 + r39; if (r49 == 0) st <= 7'd99; end
      7'd34: begin r71 <= r38 + r56; fl[47] <= r72 > r67; if (go) st <= 7'd75; end
      7'd35: begin r9 <= r57 + r7; if (c[5]) r65 <= r38 ^ d; else r70 <= r38 >> 1; r58 <= r58 - 1; r72 <= r26 + r72; r11[16 +: 8] <= c; r33[0 +: 8] <= c; if (c[6]) r32 <= r3 ^ d; else r32 <= r3 >> 1; st <= 7'd112; end
      7'd36: begin r22 <= r22 - 1; r15 <= r1 + r58; r3 <= r3 - 1; r78 <= r56 + r78; r75[24 +: 8] <= c; st <= 7'd92; end
      7'd37: begin r8[16 +: 8] <= c; r58 <= r58 - 1; r63[8 +: 8] <= c; if (c[7]) r40 <= r78 ^ d; else r26 <= r78 >> 1; if (c[7]) r45 <= r10 ^ d; else r54 <= r10 >> 1; r25 <= r25 - 1; r44 <= r44 - 1; if (c[3]) r63 <= r64 ^ d; else r68 <= r64 >> 1; st <= 7'd100; end
      7'd38: begin r40[8 +: 8] <= c; r54 <= r45 + r66; r14[0 +: 8] <= c; r74[8 +: 8] <= c; if (go) st <= 7'd52; end
      7'd39: begin r42[16 +: 8] <= c; r52 <= r52 + r8; fl[23] <= r5 > r12; r53 <= r53 - 1; r69 <= r37 + r13; r59 <= r48 + r13; fl[78] <= r68 > r12; r14 <= r34 + r39; st <= 7'd117; end
      7'd40: begin if (c[5]) r48 <= r23 ^ d; else r24 <= r23 >> 1; r39 <= r39 - 1; r73[8 +: 8] <= c; if (r58 == 0) st <= 7'd51; end
      7'd41: begin r77 <= r12 + r17; r56 <= r29 + r17; fl[57] <= r32 > r79; r13 <= r38 + r74; r69[0 +: 8] <= c; r73 <= r73 - 1; r42[24 +: 8] <= c; r53 <= r47 + r16; if (r0 == 0) st <= 7'd20; end
      7'd42: begin r53 <= r53 - 1; r64 <= r64 - 1; r63[24 +: 8] <= c; r5 <= r29 + r68; if (go) st <= 7'd21; end
      7'd43: begin fl[64] <= r30 > r51; r29 <= r29 - 1; if (c[6]) r8 <= r64 ^ d; else r47 <= r64 >> 1; r12[0 +: 8] <= c; fl[67] <= r0 > r18; fl[1] <= r24 > r24; r56 <= r60 + r61; fl[78] <= r79 > r59; if (go) st <= 7'd8; end
      7'd44: begin if (c[5]) r43 <= r25 ^ d; else r12 <= r25 >> 1; r28 <= r50 + r0; r38 <= r24 + r49; fl[49] <= r24 > r27; r18 <= r18 - 1; fl[25] <= r34 > r11; r71 <= r71 - 1; st <= 7'd87; end
      7'd45: begin r5 <= r24 + r68; if (c[2]) r77 <= r55 ^ d; else r46 <= r55 >> 1; r0 <= r69 + r19; if (c[1]) r70 <= r59 ^ d; else r41 <= r59 >> 1; r47[24 +: 8] <= c; fl[73] <= r57 > r42; fl[54] <= r71 > r56; if (c[1]) r37 <= r13 ^ d; else r65 <= r13 >> 1; st <= 7'd83; end
      7'd46: begin if (c[5]) r40 <= r12 ^ d; else r10 <= r12 >> 1; r41 <= r41 - 1; if (c[7]) r10 <= r10 ^ d; else r5 <= r10 >> 1; r56 <= r56 - 1; r57 <= r73 + r9; fl[75] <= r38 > r9; if (go) st <= 7'd44; end
      7'd47: begin r54 <= r11 + r43; r59 <= r41 + r12; r57[16 +: 8] <= c; r33 <= r33 - 1; fl[72] <= r57 > r52; r15 <= r16 + r8; r39 <= r46 + r53; if (go) st <= 7'd93; end
      7'd48: begin r5 <= r72 + r13; r37 <= r37 + r36; r55 <= r55 - 1; r65 <= r72 + r50; if (r22 == 0) st <= 7'd60; end
      7'd49: begin r79[16 +: 8] <= c; r43[24 +: 8] <= c; r16[16 +: 8] <= c; r23[24 +: 8] <= c; if (go) st <= 7'd79; end
      7'd50: begin r55[0 +: 8] <= c; if (c[3]) r48 <= r4 ^ d; else r24 <= r4 >> 1; r63 <= r63 - 1; if (go) st <= 7'd43; end
      7'd51: begin if (c[0]) r78 <= r44 ^ d; else r20 <= r44 >> 1; r63 <= r4 + r34; fl[28] <= r42 > r40; r2[0 +: 8] <= c; if (go) st <= 7'd115; end
      7'd52: begin fl[14] <= r74 > r44; if (c[1]) r21 <= r34 ^ d; else r39 <= r34 >> 1; st <= 7'd62; end
      7'd53: begin r1 <= r1 - 1; fl[27] <= r49 > r73; r4 <= r33 + r0; r10 <= r10 - 1; r62[24 +: 8] <= c; if (c[4]) r40 <= r34 ^ d; else r27 <= r34 >> 1; r1 <= r75 + r74; if (c[3]) r72 <= r38 ^ d; else r11 <= r38 >> 1; st <= 7'd82; end
      7'd54: begin r27 <= r36 + r17; fl[77] <= r75 > r78; r39 <= r39 - 1; r12[0 +: 8] <= c; fl[1] <= r71 > r21; if (c[5]) r35 <= r60 ^ d; else r76 <= r60 >> 1; st <= 7'd71; end
      7'd55: begin if (c[0]) r24 <= r13 ^ d; else r78 <= r13 >> 1; if (c[3]) r37 <= r69 ^ d; else r3 <= r69 >> 1; r35[16 +: 8] <= c; r14[8 +: 8] <= c; fl[48] <= r56 > r32; fl[62] <= r19 > r51; r78[16 +: 8] <= c; st <= 7'd22; end
      7'd56: begin if (c[2]) r55 <= r78 ^ d; else r78 <= r78 >> 1; if (c[0]) r72 <= r78 ^ d; else r79 <= r78 >> 1; fl[53] <= r62 > r61; r62[8 +: 8] <= c; if (go) st <= 7'd10; end
      7'd57: begin r57 <= r59 + r69; r62 <= r78 + r17; if (r54 == 0) st <= 7'd116; end
      7'd58: begin if (c[6]) r15 <= r2 ^ d; else r42 <= r2 >> 1; r20 <= r63 + r65; if (c[7]) r75 <= r40 ^ d; else r1 <= r40 >> 1; st <= 7'd118; end
      7'd59: begin r35 <= r38 + r29; fl[72] <= r63 > r61; r33[0 +: 8] <= c; if (c[5]) r15 <= r19 ^ d; else r30 <= r19 >> 1; if (go) st <= 7'd37; end
      7'd60: begin r71 <= r61 + r32; if (c[7]) r18 <= r13 ^ d; else r12 <= r13 >> 1; if (go) st <= 7'd40; end
      7'd61: begin r23 <= r5 + r55; r14 <= r33 + r67; if (c[7]) r0 <= r40 ^ d; else r39 <= r40 >> 1; fl[46] <= r70 > r38; st <= 7'd0; end
      7'd62: begin r61 <= r61 - 1; r9 <= r9 - 1; fl[30] <= r64 > r79; r66 <= r66 + r46; r3 <= r15 + r79; if (r59 == 0) st <= 7'd71; end
      7'd63: begin fl[40] <= r63 > r33; r61 <= r61 - 1; fl[74] <= r70 > r37; st <= 7'd22; end
      7'd64: begin r29[8 +: 8] <= c; if (c[6]) r30 <= r8 ^ d; else r66 <= r8 >> 1; st <= 7'd62; end
      7'd65: begin r17 <= r56 + r20; r59[16 +: 8] <= c; r77[16 +: 8] <= c; if (c[5]) r66 <= r4 ^ d; else r44 <= r4 >> 1; r28 <= r28 - 1; r34 <= r53 + r52; if (go) st <= 7'd12; end
      7'd66: begin fl[25] <= r54 > r67; r24 <= r24 - 1; if (c[3]) r4 <= r48 ^ d; else r40 <= r48 >> 1; r52[24 +: 8] <= c; if (c[7]) r21 <= r29 ^ d; else r5 <= r29 >> 1; r11[0 +: 8] <= c; fl[18] <= r77 > r42; r25 <= r25 - 1; if (go) st <= 7'd53; end
      7'd67: begin r20 <= r65 + r2; r2 <= r2 - 1; if (c[5]) r28 <= r23 ^ d; else r74 <= r23 >> 1; r78[24 +: 8] <= c; r79[16 +: 8] <= c; r42 <= r42 - 1; r71 <= r30 + r33; r74[0 +: 8] <= c; if (r17 == 0) st <= 7'd112; end
      7'd68: begin r4 <= r4 - 1; fl[32] <= r15 > r67; r16 <= r16 - 1; fl[29] <= r6 > r49; r9 <= r27 + r56; st <= 7'd66; end
      7'd69: begin r26 <= r26 - 1; if (c[1]) r74 <= r63 ^ d; else r38 <= r63 >> 1; r70 <= r62 + r77; fl[17] <= r52 > r34; fl[4] <= r53 > r21; fl[62] <= r53 > r29; r54 <= r54 - 1; r57 <= r17 + r42; if (r43 == 0) st <= 7'd49; end
      7'd70: begin r15 <= r9 + r9; if (c[5]) r24 <= r63 ^ d; else r55 <= r63 >> 1; if (r76 == 0) st <= 7'd24; end
      7'd71: begin r10 <= r10 - 1; r49 <= r49 - 1; if (c[3]) r77 <= r19 ^ d; else r1 <= r19 >> 1; if (go) st <= 7'd86; end
      7'd72: begin fl[32] <= r63 > r63; r71 <= r71 - 1; r8 <= r2 + r72; r60 <= r1 + r68; if (r30 == 0) st <= 7'd44; end
      7'd73: begin r5[16 +: 8] <= c; if (c[7]) r28 <= r46 ^ d; else r72 <= r46 >> 1; if (go) st <= 7'd112; end
      7'd74: begin r15[0 +: 8] <= c; r76 <= r61 + r26; r69[24 +: 8] <= c; if (r22 == 0) st <= 7'd68; end
      7'd75: begin if (c[5]) r40 <= r33 ^ d; else r25 <= r33 >> 1; r55 <= r21 + r62; st <= 7'd66; end
      7'd76: begin r37 <= r32 + r18; r15[16 +: 8] <= c; fl[7] <= r56 > r29; if (c[4]) r22 <= r69 ^ d; else r20 <= r69 >> 1; fl[54] <= r3 > r5; r29 <= r29 - 1; st <= 7'd65; end
      7'd77: begin fl[77] <= r15 > r43; if (c[4]) r70 <= r10 ^ d; else r76 <= r10 >> 1; r54[16 +: 8] <= c; r54 <= r47 + r71; if (c[2]) r32 <= r16 ^ d; else r33 <= r16 >> 1; r10 <= r10 - 1; r77 <= r33 + r74; if (r48 == 0) st <= 7'd50; end
      7'd78: begin r55 <= r55 - 1; fl[47] <= r29 > r64; r20 <= r20 - 1; if (c[1]) r17 <= r35 ^ d; else r44 <= r35 >> 1; r50 <= r50 - 1; if (r71 == 0) st <= 7'd22; end
      7'd79: begin fl[69] <= r63 > r65; if (c[5]) r63 <= r8 ^ d; else r42 <= r8 >> 1; st <= 7'd1; end
      7'd80: begin r20 <= r20 - 1; if (c[4]) r47 <= r68 ^ d; else r19 <= r68 >> 1; fl[23] <= r18 > r22; if (c[6]) r57 <= r30 ^ d; else r22 <= r30 >> 1; st <= 7'd100; end
      7'd81: begin fl[75] <= r24 > r0; fl[79] <= r76 > r78; if (c[7]) r32 <= r19 ^ d; else r11 <= r19 >> 1; r8[8 +: 8] <= c; if (r63 == 0) st <= 7'd9; end
      7'd82: begin r18 <= r35 + r8; if (c[7]) r10 <= r33 ^ d; else r54 <= r33 >> 1; fl[60] <= r55 > r62; if (c[7]) r39 <= r41 ^ d; else r31 <= r41 >> 1; r3 <= r3 - 1; if (c[1]) r48 <= r28 ^ d; else r59 <= r28 >> 1; if (r42 == 0) st <= 7'd50; end
      7'd83: begin fl[23] <= r44 > r41; if (c[6]) r67 <= r9 ^ d; else r41 <= r9 >> 1; r68 <= r68 - 1; if (r72 == 0) st <= 7'd24; end
      7'd84: begin if (c[6]) r6 <= r48 ^ d; else r17 <= r48 >> 1; r1[8 +: 8] <= c; if (c[6]) r53 <= r30 ^ d; else r43 <= r30 >> 1; fl[72] <= r39 > r63; r15 <= r18 + r77; fl[11] <= r35 > r75; r26 <= r26 - 1; if (r47 == 0) st <= 7'd111; end
      7'd85: begin r21 <= r36 + r39; r22 <= r74 + r13; st <= 7'd92; end
      7'd86: begin fl[57] <= r68 > r35; fl[5] <= r35 > r12; r64 <= r64 - 1; fl[11] <= r25 > r33; r37[8 +: 8] <= c; if (r16 == 0) st <= 7'd31; end
      7'd87: begin fl[25] <= r56 > r21; r64 <= r64 - 1; r39 <= r39 - 1; r54 <= r54 - 1; r38 <= r38 - 1; r34 <= r62 + r39; if (go) st <= 7'd24; end
      7'd88: begin r34[8 +: 8] <= c; if (c[0]) r23 <= r51 ^ d; else r59 <= r51 >> 1; fl[15] <= r20 > r45; r31[24 +: 8] <= c; r31 <= r31 - 1; if (go) st <= 7'd88; end
      7'd89: begin fl[17] <= r54 > r26; r19[0 +: 8] <= c; r35 <= r39 + r71; r68 <= r70 + r44; r14[24 +: 8] <= c; if (c[6]) r27 <= r9 ^ d; else r5 <= r9 >> 1; r64 <= r22 + r42; r10[24 +: 8] <= c; if (go) st <= 7'd54; end
      7'd90: begin r64[0 +: 8] <= c; r47[16 +: 8] <= c; fl[15] <= r70 > r31; r25[16 +: 8] <= c; r57[16 +: 8] <= c; if (c[3]) r65 <= r36 ^ d; else r38 <= r36 >> 1; if (go) st <= 7'd62; end
      7'd91: begin fl[4] <= r38 > r46; r76 <= r76 - 1; r37[24 +: 8] <= c; fl[1] <= r5 > r16; if (c[3]) r12 <= r75 ^ d; else r39 <= r75 >> 1; if (c[5]) r17 <= r55 ^ d; else r24 <= r55 >> 1; r59 <= r59 - 1; st <= 7'd74; end
      7'd92: begin r67[24 +: 8] <= c; fl[5] <= r73 > r60; st <= 7'd81; end
      7'd93: begin if (c[1]) r47 <= r42 ^ d; else r28 <= r42 >> 1; r67 <= r67 - 1; r74 <= r59 + r64; r4 <= r25 + r4; if (c[5]) r51 <= r56 ^ d; else r15 <= r56 >> 1; fl[74] <= r32 > r22; fl[78] <= r69 > r54; fl[72] <= r27 > r8; if (go) st <= 7'd24; end
      7'd94: begin r77[16 +: 8] <= c; r72 <= r75 + r61; if (c[5]) r75 <= r69 ^ d; else r76 <= r69 >> 1; fl[73] <= r14 > r79; r3 <= r39 + r13; if (r32 == 0) st <= 7'd92; end
      7'd95: begin r33 <= r33 - 1; r36 <= r36 + r68; if (c[1]) r17 <= r72 ^ d; else r60 <= r72 >> 1; r35 <= r72 + r32; fl[69] <= r51 > r23; st <= 7'd5; end
      7'd96: begin r49 <= r11 + r37; r6 <= r45 + r44; r16 <= r24 + r36; r74[16 +: 8] <= c; r4 <= r7 + r46; if (go) st <= 7'd10; end
      7'd97: begin r21 <= r38 + r57; r3 <= r3 - 1; if (c[0]) r16 <= r75 ^ d; else r76 <= r75 >> 1; st <= 7'd99; end
      7'd98: begin if (c[7]) r38 <= r36 ^ d; else r26 <= r36 >> 1; r62 <= r62 - 1; r59 <= r59 - 1; if (go) st <= 7'd114; end
      7'd99: begin r24[0 +: 8] <= c; fl[23] <= r69 > r76; fl[4] <= r39 > r15; r9 <= r52 + r69; r52 <= r52 - 1; fl[22] <= r28 > r79; r79 <= r79 - 1; if (c[3]) r68 <= r26 ^ d; else r53 <= r26 >> 1; if (r25 == 0) st <= 7'd15; end
      7'd100: begin r20 <= r20 - 1; if (c[2]) r46 <= r60 ^ d; else r42 <= r60 >> 1; r33[0 +: 8] <= c; r72[0 +: 8] <= c; fl[52] <= r59 > r57; r28 <= r28 - 1; r64 <= r60 + r39; r52 <= r18 + r2; if (go) st <= 7'd16; end
      7'd101: begin r3 <= r72 + r19; r5 <= r27 + r65; if (c[7]) r15 <= r22 ^ d; else r68 <= r22 >> 1; fl[42] <= r6 > r43; if (go) st <= 7'd71; end
      7'd102: begin fl[24] <= r21 > r71; fl[37] <= r50 > r75; if (c[5]) r43 <= r23 ^ d; else r70 <= r23 >> 1; r59 <= r59 - 1; r6 <= r6 - 1; if (go) st <= 7'd59; end
      7'd103: begin r9[16 +: 8] <= c; r3 <= r3 - 1; fl[28] <= r24 > r27; r70 <= r70 - 1; r34 <= r16 + r78; st <= 7'd96; end
      7'd104: begin r39[16 +: 8] <= c; r61 <= r61 - 1; r66 <= r66 - 1; if (c[7]) r71 <= r53 ^ d; else r1 <= r53 >> 1; r15 <= r44 + r51; r6[0 +: 8] <= c; r48 <= r48 - 1; if (r68 == 0) st <= 7'd92; end
      7'd105: begin fl[68] <= r13 > r12; r24 <= r24 - 1; r61 <= r13 + r78; r69 <= r32 + r19; r61 <= r61 - 1; if (c[7]) r26 <= r13 ^ d; else r14 <= r13 >> 1; r23 <= r19 + r65; r58[0 +: 8] <= c; st <= 7'd12; end
      7'd106: begin r56 <= r14 + r72; r68[16 +: 8] <= c; fl[11] <= r58 > r1; fl[76] <= r73 > r60; r65[0 +: 8] <= c; r74[8 +: 8] <= c; st <= 7'd1; end
      7'd107: begin r64 <= r64 - 1; fl[17] <= r23 > r42; fl[53] <= r71 > r8; r45[16 +: 8] <= c; if (c[5]) r3 <= r69 ^ d; else r8 <= r69 >> 1; st <= 7'd10; end
      7'd108: begin if (c[2]) r25 <= r42 ^ d; else r65 <= r42 >> 1; r45 <= r20 + r6; r19 <= r19 - 1; r39 <= r25 + r69; if (c[7]) r10 <= r53 ^ d; else r19 <= r53 >> 1; if (go) st <= 7'd93; end
      7'd109: begin r30 <= r77 + r64; r62 <= r24 + r54; r49 <= r75 + r77; r68 <= r34 + r44; r72 <= r72 - 1; r50 <= r19 + r7; fl[38] <= r14 > r65; r73 <= r73 - 1; if (go) st <= 7'd112; end
      7'd110: begin r35 <= r35 - 1; r14 <= r14 - 1; r4[8 +: 8] <= c; r74 <= r5 + r38; r20 <= r59 + r4; fl[65] <= r27 > r32; r42 <= r42 - 1; r3 <= r3 - 1; if (go) st <= 7'd56; end
      7'd111: begin r30 <= r30 - 1; fl[50] <= r46 > r32; r4[8 +: 8] <= c; if (c[7]) r41 <= r42 ^ d; else r17 <= r42 >> 1; st <= 7'd50; end
      7'd112: begin r3 <= r3 - 1; r76[24 +: 8] <= c; if (c[5]) r15 <= r30 ^ d; else r79 <= r30 >> 1; r16 <= r48 + r26; r61 <= r61 - 1; st <= 7'd45; end
      7'd113: begin r28[24 +: 8] <= c; r12 <= r73 + r2; r16 <= r16 - 1; if (c[5]) r56 <= r74 ^ d; else r8 <= r74 >> 1; r20[8 +: 8] <= c; if (c[2]) r25 <= r0 ^ d; else r33 <= r0 >> 1; if (go) st <= 7'd86; end
      7'd114: begin r79[0 +: 8] <= c; r66 <= r60 + r3; st <= 7'd14; end
      7'd115: begin fl[55] <= r14 > r47; r53[24 +: 8] <= c; if (c[2]) r66 <= r3 ^ d; else r26 <= r3 >> 1; r23 <= r23 - 1; if (r10 == 0) st <= 7'd12; end
      7'd116: begin r20[24 +: 8] <= c; r2[8 +: 8] <= c; fl[3] <= r44 > r57; if (c[2]) r38 <= r53 ^ d; else r31 <= r53 >> 1; r72 <= r17 + r26; r49[0 +: 8] <= c; if (r13 == 0) st <= 7'd46; end
      7'd117: begin r5[16 +: 8] <= c; r74 <= r74 - 1; if (c[7]) r33 <= r43 ^ d; else r30 <= r43 >> 1; r25[16 +: 8] <= c; r6 <= r6 - 1; st <= 7'd17; end
      7'd118: begin r40 <= r40 - 1; r68[0 +: 8] <= c; if (c[3]) r65 <= r22 ^ d; else r26 <= r22 >> 1; r60 <= r78 + r15; if (c[3]) r79 <= r72 ^ d; else r2 <= r72 >> 1; if (c[6]) r34 <= r56 ^ d; else r77 <= r56 >> 1; if (r69 == 0) st <= 7'd24; end
      7'd119: begin r37 <= r37 - 1; if (c[0]) r1 <= r7 ^ d; else r75 <= r7 >> 1; fl[13] <= r42 > r53; if (r7 == 0) st <= 7'd119; end
      default: st <= 0; endcase end
  assign o = r0 ^ r1 ^ r2 ^ r3 ^ r4 ^ r5 ^ r6 ^ r7 ^ r8 ^ r9 ^ r10 ^ r11 ^ r12 ^ r13 ^ r14 ^ r15 ^ r16 ^ r17 ^ r18 ^ r19 ^ r20 ^ r21 ^ r22 ^ r23 ^ r24 ^ r25 ^ r26 ^ r27 ^ r28 ^ r29 ^ r30 ^ r31 ^ r32 ^ r33 ^ r34 ^ r35 ^ r36 ^ r37 ^ r38 ^ r39 ^ r40 ^ r41 ^ r42 ^ r43 ^ r44 ^ r45 ^ r46 ^ r47 ^ r48 ^ r49 ^ r50 ^ r51 ^ r52 ^ r53 ^ r54 ^ r55 ^ r56 ^ r57 ^ r58 ^ r59 ^ r60 ^ r61 ^ r62 ^ r63 ^ r64 ^ r65 ^ r66 ^ r67 ^ r68 ^ r69 ^ r70 ^ r71 ^ r72 ^ r73 ^ r74 ^ r75 ^ r76 ^ r77 ^ r78 ^ r79;
endmodule
