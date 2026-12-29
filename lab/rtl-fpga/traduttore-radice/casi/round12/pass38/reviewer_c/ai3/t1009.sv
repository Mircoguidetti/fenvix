
module t1009(input logic clk, rst_n, v, input logic [3:0] c, input logic [1:0] be, input logic [1:0][6:0] ia, ib, output logic [13:0] o0, output logic [13:0] o1, output logic [13:0] o2, output logic [13:0] o3, output logic [13:0] o4, output logic [13:0] o5, output logic [13:0] o6);
  logic [1:0][6:0] x1;
  logic [1:0] ptr2;
  logic [1:0] gnt3;
  logic [1:0][6:0] x4;
  logic [1:0][6:0] x5;
  typedef enum logic [1:0] {st_6_I, st_6_R, st_6_D, st_6_X} st_6;
  st_6 q7;
  st_6 n8;
  logic [3:0] cnt9;
  logic [1:0][6:0] x10;
  logic [1:0][6:0] x11;
  logic [1:0] ptr12;
  logic [1:0] gnt13;
  logic [1:0][6:0] x14;
  typedef enum logic [1:0] {st_15_I, st_15_R, st_15_D, st_15_X} st_15;
  st_15 q16;
  st_15 n17;
  logic [3:0] cnt18;
  logic [1:0][6:0] x19;
  logic [1:0][6:0] x20;
  assign gnt3 = |(be & ptr2) ? (be & ptr2) & -(be & ptr2) : be & -be;
  always_ff @(posedge clk) if (!rst_n) begin ptr2 <= '1; end else begin if (v & |gnt3) ptr2 <= ~((gnt3 - 1'b1) | gnt3); end
  always_comb begin x1 = '0; for (int i=0;i<2;i++) x1[0] |= ib[i] & {7{gnt3[i]}}; x1[1] ^= 7'(gnt3); end
  always_ff @(posedge clk) if (!rst_n) begin x4 <= '0; end else begin x4 <= x1; end
  always_comb begin n8 = q7; x5 = '0; case (q7) st_6_I: if (v) n8 = st_6_R; st_6_R: begin x5 = ib; if (cnt9 == 4'd8) n8 = st_6_D; end st_6_D: begin x5[0] = 7'(cnt9); n8 = c[1] ? st_6_I : st_6_R; end default: n8 = st_6_I; endcase end
  always_ff @(posedge clk) if (!rst_n) begin q7 <= st_6_I; cnt9 <= '0; end else begin q7 <= n8; if (q7 == st_6_R) cnt9 <= cnt9 + 1'b1; else cnt9 <= '0; end
  function automatic logic [2:0] lz10(input logic [6:0] x); logic [2:0] r; r = '0; for (int i=6;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<2;i++) begin : gx10 logic [2:0] n; assign n = lz10(x4[i]); always_comb begin x10[i] = x4[i] << n; x10[i][2:0] = x10[i][2:0] ^ n[2:0]; end end
  assign gnt13 = |(be & ptr12) ? (be & ptr12) & -(be & ptr12) : be & -be;
  always_ff @(posedge clk) if (!rst_n) begin ptr12 <= '1; end else begin if (v & |gnt13) ptr12 <= ~((gnt13 - 1'b1) | gnt13); end
  always_comb begin x11 = '0; for (int i=0;i<2;i++) x11[0] |= x4[i] & {7{gnt13[i]}}; x11[1] ^= 7'(gnt13); end
  always_comb begin n17 = q16; x14 = '0; case (q16) st_15_I: if (v) n17 = st_15_R; st_15_R: begin x14 = x1; if (cnt18 == 4'd3) n17 = st_15_D; end st_15_D: begin x14[0] = 7'(cnt18); n17 = c[1] ? st_15_I : st_15_R; end default: n17 = st_15_I; endcase end
  always_ff @(posedge clk) if (!rst_n) begin q16 <= st_15_I; cnt18 <= '0; end else begin q16 <= n17; if (q16 == st_15_R) cnt18 <= cnt18 + 1'b1; else cnt18 <= '0; end
  for (genvar i=0;i<2;i++) begin : gx20 always_ff @(posedge clk) if (!rst_n) begin x20[i] <= 7'(i); end else begin if (be[i]) begin x20[i] <= x5[i] + 7'(i); end end end
  assign o0 = x1;
  assign o1 = x4;
  assign o2 = x5;
  assign o3 = x10;
  assign o4 = x11;
  assign o5 = x14;
  assign o6 = x20;
endmodule
