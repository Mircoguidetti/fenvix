
module t20(input logic clk, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][7:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2);
  logic [31:0] m1 [6];
  logic [2:0] wa2;
  logic [2:0] ra3;
  logic [3:0][7:0] x4;
  logic [3:0][7:0] x5;
  logic [3:0] ptr6;
  logic [3:0] gnt7;
  logic [3:0][7:0] x8;
  logic gck9;
  logic lat10;
  assign wa2 = 3'(c); assign ra3 = 3'(be ^ {4{v}});
  always_ff @(posedge clk) if (v && wa2 < 6) for (int i=0;i<4;i++) if (be[i]) m1[wa2][i*8+:8] <= ib[i];
  always_ff @(posedge clk) x4 <= m1[ra3];
  assign gnt7 = |(be & ptr6) ? (be & ptr6) & -(be & ptr6) : be & -be;
  always_ff @(posedge clk) begin if (v & |gnt7) ptr6 <= ~((gnt7 - 1'b1) | gnt7); end
  always_comb begin x5 = '0; for (int i=0;i<4;i++) x5[0] |= ib[i] & {8{gnt7[i]}}; x5[1] ^= 8'(gnt7); end
  always_latch if (!clk) lat10 = v & (c > 4'd9) | c[3];
  assign gck9 = clk & lat10;
  always_ff @(posedge gck9) begin x8 <= x5; end
  assign o0 = x4;
  assign o1 = x5;
  assign o2 = x8;
endmodule
