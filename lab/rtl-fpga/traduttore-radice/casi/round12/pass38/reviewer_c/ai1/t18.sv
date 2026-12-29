
module t18(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][7:0] ia, ib, output logic [15:0] o0, output logic [15:0] o1, output logic [15:0] o2, output logic [15:0] o3);
  logic [1:0][7:0] x1;
  logic gck2;
  logic lat3;
  logic [1:0][7:0] x4;
  logic [1:0] ptr5;
  logic [1:0] gnt6;
  logic [1:0][7:0] x7;
  logic [1:0][7:0] x8;
  always_latch if (!clk) lat3 = v & c[1] | c[3];
  assign gck2 = clk & lat3;
  always_ff @(posedge gck2) begin x1 <= ib; end
  assign gnt6 = |(be & ptr5) ? (be & ptr5) & -(be & ptr5) : be & -be;
  always_ff @(posedge clk) begin if (v & |gnt6) ptr5 <= ~((gnt6 - 1'b1) | gnt6); end
  always_comb begin x4 = '0; for (int i=0;i<2;i++) x4[1] |= x1[i] & {8{gnt6[i]}}; x4[1] ^= 8'(gnt6); end
  for (genvar i=0;i<2;i++) begin : gx7 always_ff @(posedge clk) begin if (be[i]) begin x7[i] <= x4[i] + 8'(i); end end end
  always_comb for (int i=0;i<2;i++) begin unique case (c[1:0]) 2'd0: x8[i] = 8'(16'($signed(x1[i])) * 16'($signed(x7[i])) >>> 4); 2'd1: x8[i] = 8'((9'(x1[i]) + 9'(x7[i])) >> 1); 2'd2: x8[i] = $signed(x1[i]) < 0 ? -x1[i] : x1[i]; default: x8[i] = 8'($signed(x1[i]) * $signed(x7[i])); endcase end
  assign o0 = x1;
  assign o1 = x4;
  assign o2 = x7;
  assign o3 = x8;
endmodule
