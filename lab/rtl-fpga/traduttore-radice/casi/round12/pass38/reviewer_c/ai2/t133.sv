
module t133(input logic clk, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][11:0] ia, ib, output logic [47:0] o0, output logic [47:0] o1, output logic [47:0] o2, output logic [47:0] o3, output logic [47:0] o4, output logic [47:0] o5, output logic [47:0] o6);
  logic [47:0] m1 [16];
  logic [3:0] wa2;
  logic [3:0] ra3;
  logic [3:0][11:0] x4;
  logic [3:0][11:0] x5;
  logic [3:0][11:0] x6;
  logic [47:0] m7 [4];
  logic [1:0] wa8;
  logic [1:0] ra9;
  logic [3:0][11:0] x10;
  logic [3:0][47:0] m11;
  logic [1:0] wa12;
  logic [1:0] ra13;
  logic [3:0][11:0] x14;
  logic signed [26:0] s15;
  logic [3:0][11:0] x16;
  logic signed [30:0] acc17;
  logic signed [30:0] r18;
  logic [3:0][11:0] x19;
  always_ff @(posedge clk) if (!rst_n) begin wa2 <= '0; ra3 <= '0; end else begin if (v) begin wa2 <= wa2 + 1'b1; end if (c[2]) begin ra3 <= ra3 + 1'b1; end end
  always_ff @(posedge clk) if (v) m1[wa2] <= ia ^ ia;
  always_ff @(posedge clk) x4 <= m1[ra3];
  always_comb for (int i=0;i<4;i++) x5[i] = ib[(i + ia[0][1:0]) % 4];
  always_ff @(posedge clk) if (!rst_n) begin x6 <= '0; end else begin if (v) begin x6 <= x5; end end
  always_ff @(posedge clk) if (!rst_n) begin wa8 <= '0; ra9 <= '0; end else begin if (v) begin wa8 <= wa8 + 1'b1; end if (c[1]) begin ra9 <= ra9 + 1'b1; end end
  always_ff @(posedge clk) if (v) m7[wa8] <= x6 ^ ib;
  assign x10 = (v && wa8 == ra9) ? ib : m7[ra9];
  always_ff @(posedge clk) if (!rst_n) begin wa12 <= '0; ra13 <= '0; end else begin if (v) begin wa12 <= wa12 + 1'b1; end if (c[0]) begin ra13 <= ra13 + 1'b1; end end
  always_ff @(posedge clk) if (v) m11[wa12] <= ib ^ x6;
  assign x14 = m11[ra13];
  always_comb begin s15 = '0; for (int i=0;i<4;i++) s15 += 27'($signed(ib[i]) * $signed(x10[i])); end
  always_ff @(posedge clk) if (!rst_n) begin acc17 <= '0; end else begin acc17 <= (|c[3:1]) ? 31'(s15) : acc17 + s15; end
  assign r18 = (acc17 + 31'sd256) >>> 9;
  always_comb for (int i=0;i<4;i++) if (r18 > 31'sd2047) x16[i] = 12'(31'sd2047); else if (r18 < -31'sd2048) x16[i] = {1'b1,{11{1'b0}}}; else x16[i] = 12'(r18) ^ ib[i];
  assign x19 = 48'({x5,x5} >> (x5[0][1:0] * 12));
  assign o0 = x4;
  assign o1 = x5;
  assign o2 = x6;
  assign o3 = x10;
  assign o4 = x14;
  assign o5 = x16;
  assign o6 = x19;
endmodule
