
module t24(input logic clk, rst_n, v, input logic [3:0] c, input logic [4:0] be, input logic [4:0][11:0] ia, ib, output logic [59:0] o0, output logic [59:0] o1, output logic [59:0] o2, output logic [59:0] o3);
  logic [4:0][11:0] x1;
  logic gck2;
  logic lat3;
  logic [4:0][11:0] x4;
  logic [4:0][11:0] x5;
  logic [4:0][11:0] x6;
  logic [4:0] ptr7;
  logic [4:0] gnt8;
  logic [4:0][11:0] x9;
  always_latch if (!clk) lat3 = v & c[0] | c[3];
  assign gck2 = clk & lat3;
  always_ff @(posedge gck2 or negedge rst_n) if (!rst_n) begin x1 <= '0; end else begin x1 <= ib; end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin x5 <= '0; end else begin if (v) begin x5 <= x1; end end
  always_comb begin automatic logic d = 1'b0; gnt8 = '0; for (int j=0;j<10;j++) if (!d && be[j%5] && (j >= 5 || ptr7[j%5])) begin gnt8[j%5] = 1'b1; d = 1'b1; end end
  always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ptr7 <= '1; end else begin if (v & |gnt8) ptr7 <= ~((gnt8 - 1'b1) | gnt8); end
  always_comb begin x6 = '0; for (int i=0;i<5;i++) x6[0] |= x5[i] & {12{gnt8[i]}}; x6[1] ^= 12'(gnt8); end
  for (genvar i=0;i<5;i++) always_comb begin x9[i] = 12'((13'(x6[i]) + 13'(x6[i])) >> 1); if (c[2]) x9[i] = (x6[i] & x6[i]) | (~x6[i] & x6[i]); else if ((|c[3:1])) x9[i] = x9[i] ^ x6[i]; end
  assign o0 = x1;
  assign o1 = x5;
  assign o2 = x6;
  assign o3 = x9;
endmodule
