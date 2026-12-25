// a register file of 64 registers, each with its own clock gate; the address to write is the result of an adder made of full adders
module icg_cell(input clk, en, output gclk); reg l; always_latch if (!clk) l = en; assign gclk = clk & l; endmodule
module icg_fa(input a, b, ci, output s, co); // nine NAND gates
  wire n1 = ~(a & b), n2 = ~(a & n1), n3 = ~(b & n1), h = ~(n2 & n3), n4 = ~(h & ci), n5 = ~(h & n4), n6 = ~(ci & n4); assign s = ~(n5 & n6); assign co = ~(n1 & n4); endmodule
module icg_reg(input clk, en, input [31:0] d, output reg [31:0] q); wire g; icg_cell c(clk, en, g); always @(posedge g) q <= d; endmodule
module icgn(input clk, we, input [31:0] base, offset, d, input [5:0] ra, output [31:0] rd);
  reg [31:0] b, o; reg w; always @(posedge clk) begin b <= base; o <= offset; w <= we; end
  wire c0, c1, c2, c3, c4, c5, c6, c7, c8, c9, c10, c11, c12, c13, c14, c15, c16, c17, c18, c19, c20, c21, c22, c23, c24, c25, c26, c27, c28, c29, c30, c31, c32; wire [31:0] s; assign c0 = 1'b0;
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
  wire hit = s[31:8] == 0; wire [31:0] q [0:63];
  generate for (i = 0; i < 64; i = i + 1) begin : r icg_reg u(clk, w & hit & (s[7:2] == i), d, q[i]); end endgenerate
  assign rd = q[ra];
endmodule
