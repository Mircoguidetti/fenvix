// a register file of 128 registers, each with its own clock gate; the address to write is the result of a 64-bit adder made of full adders
module icg_cell(input clk, en, output gclk); reg l; always_latch if (!clk) l = en; assign gclk = clk & l; endmodule
module icg_fa(input a, b, ci, output s, co); // nine NAND gates
  wire n1 = ~(a & b), n2 = ~(a & n1), n3 = ~(b & n1), h = ~(n2 & n3), n4 = ~(h & ci), n5 = ~(h & n4), n6 = ~(ci & n4); assign s = ~(n5 & n6); assign co = ~(n1 & n4); endmodule
module icg_reg(input clk, en, input [31:0] d, output reg [31:0] q); wire g; icg_cell c(clk, en, g); always @(posedge g) q <= d; endmodule
module icgm(input clk, we, input [63:0] base, offset, input [31:0] d, input [6:0] ra, output [31:0] rd);
  reg [63:0] b, o; reg w; always @(posedge clk) begin b <= base; o <= offset; w <= we; end
  wire c0, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28, c29, c30, c31, c32, c33, c34, c35, c36, c37, c38, c39, c40, c41, c42, c43, c44, c45, c46, c47, c48, c49, c50, c51, c52, c53, c54, c55, c56, c57, c58, c59, c60, c61, c62, c63, c64; wire [63:0] s; assign c0 = 1'b0;
  genvar i;
  icg_fa f0(b[0], o[0], c0, s[0], c1);
  icg_fa f1(b[1], o[1], c1, s[1], c2);
  icg_fa f2(b[2], o[2], c2, s[2], c3);
  icg_fa f3(b[3], o[3], c3, s[3], c4);
  icg_fa f4(b[4], o[4], c4, s[4], c5);
  icg_fa f5(b[5], o[5], c5, s[5], c6);
  icg_fa f6(b[6], o[6], c6, s[6], c7);
  icg_fa f7(b[7], o[7], c7, s[7], c8);
  icg_fa f8(b[8], o[8], c8, s[8], c9);
  icg_fa f9(b[9], o[9], c9, s[9], c10);
  icg_fa f10(b[10], o[10], c10, s[10], c11);
  icg_fa f11(b[11], o[11], c11, s[11], c12);
  icg_fa f12(b[12], o[12], c12, s[12], c13);
  icg_fa f13(b[13], o[13], c13, s[13], c14);
  icg_fa f14(b[14], o[14], c14, s[14], c15);
  icg_fa f15(b[15], o[15], c15, s[15], c16);
  icg_fa f16(b[16], o[16], c16, s[16], c17);
  icg_fa f17(b[17], o[17], c17, s[17], c18);
  icg_fa f18(b[18], o[18], c18, s[18], c19);
  icg_fa f19(b[19], o[19], c19, s[19], c20);
  icg_fa f20(b[20], o[20], c20, s[20], c21);
  icg_fa f21(b[21], o[21], c21, s[21], c22);
  icg_fa f22(b[22], o[22], c22, s[22], c23);
  icg_fa f23(b[23], o[23], c23, s[23], c24);
  icg_fa f24(b[24], o[24], c24, s[24], c25);
  icg_fa f25(b[25], o[25], c25, s[25], c26);
  icg_fa f26(b[26], o[26], c26, s[26], c27);
  icg_fa f27(b[27], o[27], c27, s[27], c28);
  icg_fa f28(b[28], o[28], c28, s[28], c29);
  icg_fa f29(b[29], o[29], c29, s[29], c30);
  icg_fa f30(b[30], o[30], c30, s[30], c31);
  icg_fa f31(b[31], o[31], c31, s[31], c32);
  icg_fa f32(b[32], o[32], c32, s[32], c33);
  icg_fa f33(b[33], o[33], c33, s[33], c34);
  icg_fa f34(b[34], o[34], c34, s[34], c35);
  icg_fa f35(b[35], o[35], c35, s[35], c36);
  icg_fa f36(b[36], o[36], c36, s[36], c37);
  icg_fa f37(b[37], o[37], c37, s[37], c38);
  icg_fa f38(b[38], o[38], c38, s[38], c39);
  icg_fa f39(b[39], o[39], c39, s[39], c40);
  icg_fa f40(b[40], o[40], c40, s[40], c41);
  icg_fa f41(b[41], o[41], c41, s[41], c42);
  icg_fa f42(b[42], o[42], c42, s[42], c43);
  icg_fa f43(b[43], o[43], c43, s[43], c44);
  icg_fa f44(b[44], o[44], c44, s[44], c45);
  icg_fa f45(b[45], o[45], c45, s[45], c46);
  icg_fa f46(b[46], o[46], c46, s[46], c47);
  icg_fa f47(b[47], o[47], c47, s[47], c48);
  icg_fa f48(b[48], o[48], c48, s[48], c49);
  icg_fa f49(b[49], o[49], c49, s[49], c50);
  icg_fa f50(b[50], o[50], c50, s[50], c51);
  icg_fa f51(b[51], o[51], c51, s[51], c52);
  icg_fa f52(b[52], o[52], c52, s[52], c53);
  icg_fa f53(b[53], o[53], c53, s[53], c54);
  icg_fa f54(b[54], o[54], c54, s[54], c55);
  icg_fa f55(b[55], o[55], c55, s[55], c56);
  icg_fa f56(b[56], o[56], c56, s[56], c57);
  icg_fa f57(b[57], o[57], c57, s[57], c58);
  icg_fa f58(b[58], o[58], c58, s[58], c59);
  icg_fa f59(b[59], o[59], c59, s[59], c60);
  icg_fa f60(b[60], o[60], c60, s[60], c61);
  icg_fa f61(b[61], o[61], c61, s[61], c62);
  icg_fa f62(b[62], o[62], c62, s[62], c63);
  icg_fa f63(b[63], o[63], c63, s[63], c64);
  wire hit = s[63:9] == 0; wire [31:0] q [0:127];
  generate for (i = 0; i < 128; i = i + 1) begin : r icg_reg u(clk, w & hit & (s[8:2] == i), d, q[i]); end endgenerate
  assign rd = q[ra];
endmodule
