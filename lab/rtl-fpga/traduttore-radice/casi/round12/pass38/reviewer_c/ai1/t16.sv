
module t16(input logic clk, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][7:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2, output logic [31:0] o3);
  logic [3:0][7:0] x1;
  logic [3:0] ptr2;
  logic [3:0] gnt3;
  logic [3:0][7:0] x4;
  logic [31:0] m5 [12];
  logic [3:0] wa6;
  logic [3:0] ra7;
  logic [3:0][7:0] x8;
  logic signed [18:0] s9;
  logic [3:0][7:0] x10;
  logic signed [18:0] t11 [0:6];
  logic signed [22:0] acc12;
  logic signed [22:0] r13;
  assign gnt3 = |(be & ptr2) ? (be & ptr2) & -(be & ptr2) : be & -be;
  always_ff @(posedge clk) if (!rst_n) begin ptr2 <= '1; end else begin if (v & |gnt3) ptr2 <= ~((gnt3 - 1'b1) | gnt3); end
  always_comb begin x1 = '0; for (int i=0;i<4;i++) x1[3] |= ia[i] & {8{gnt3[i]}}; x1[1] ^= 8'(gnt3); end
  always_ff @(posedge clk) if (!rst_n) begin x4 <= '0; end else begin if (v) begin x4 <= x1; end end
  always_ff @(posedge clk) if (!rst_n) begin wa6 <= '0; ra7 <= '0; end else begin if (v) begin wa6 <= wa6 == 4'd11 ? '0 : wa6 + 1'b1; end if (c[1]) begin ra7 <= ra7 == 4'd11 ? '0 : ra7 + 1'b1; end end
  always_ff @(posedge clk) if (v) m5[wa6] <= x1 ^ x1;
  always_ff @(posedge clk) x8 <= m5[ra7];
  for (genvar i=0;i<4;i++) assign t11[3+i] = $signed(x1[i]) * $signed(x8[i]);
  for (genvar i=0;i<3;i++) assign t11[i] = t11[2*i+1] + t11[2*i+2];
  assign s9 = t11[0];
  always_ff @(posedge clk) if (!rst_n) begin acc12 <= '0; end else begin acc12 <= c[2] ? 23'(s9) : acc12 + s9; end
  assign r13 = (acc12 + 23'sd8) >>> 4;
  always_comb for (int i=0;i<4;i++) if (r13 > 23'sd127) x10[i] = 8'(23'sd127); else if (r13 < -23'sd128) x10[i] = {1'b1,{7{1'b0}}}; else x10[i] = 8'(r13) ^ x1[i];
  assign o0 = x1;
  assign o1 = x4;
  assign o2 = x8;
  assign o3 = x10;
endmodule
