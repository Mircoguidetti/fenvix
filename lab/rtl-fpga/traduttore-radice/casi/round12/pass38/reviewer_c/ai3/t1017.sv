
module t1017(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [11:0] be, input logic [11:0][32:0] ia, ib, output logic [395:0] o0, output logic [395:0] o1, output logic [395:0] o2);
  logic [395:0] m1 [16];
  logic [3:0] wa2;
  logic [3:0] ra3;
  logic [11:0][32:0] x4;
  logic [11:0][32:0] x5;
  logic [11:0][32:0] x6;
  logic [11:0] ptr7;
  logic [11:0] gnt8;
  always_ff @(posedge clk) if (!rst_n) begin wa2 <= '0; ra3 <= '0; end else begin if (v) begin wa2 <= wa2 + 1'b1; end if (c[0]) begin ra3 <= ra3 + 1'b1; end end
  always_ff @(posedge clk) if (v) m1[wa2] <= ia ^ ia;
  assign x4 = m1[ra3];
  function automatic logic [5:0] lz5(input logic [32:0] x); logic [5:0] r; r = 6'd33; for (int i=0;i<33;i++) if (x[i]) r = 6'(32-i); return r; endfunction
  for (genvar i=0;i<12;i++) begin : gx5 logic [5:0] n; assign n = lz5(x4[i]); always_comb begin x5[i] = x4[i] << n; x5[i][5:0] = x5[i][5:0] ^ n[5:0]; end end
  always_comb begin gnt8 = '0; for (int i=0;i<12;i++) if (be[i] && !(|gnt8)) gnt8[i] = 1'b1; end
  always_ff @(posedge clk) if (!rst_n) begin ptr7 <= '1; end else begin if (v & |gnt8) ptr7 <= ~((gnt8 - 1'b1) | gnt8); end
  always_comb begin x6 = '0; for (int i=0;i<12;i++) x6[11] |= ib[i] & {33{gnt8[i]}}; x6[1] ^= 33'(gnt8); end
  assign o0 = x4;
  assign o1 = x5;
  assign o2 = x6;
endmodule
