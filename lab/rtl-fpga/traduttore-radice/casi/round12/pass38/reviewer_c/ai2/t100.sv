
module t100(input logic clk, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][7:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2, output logic [31:0] o3);
  logic [3:0][7:0] x1;
  logic [3:0][7:0] x2;
  logic [3:0][7:0] x3;
  logic [3:0][7:0] x4;
  logic [3:0] ptr5;
  logic [3:0] gnt6;
  logic [7:0][31:0] m7;
  logic [2:0] wa8;
  logic [2:0] ra9;
  logic [3:0][7:0] x10;
  always_ff @(posedge clk) if (!rst_n) begin x2 <= '0; end else begin for (int i=0;i<4;i++) if (be[i]) x2[i] <= ia[i]; end
  function automatic logic [3:0] lz3(input logic [7:0] x); logic [3:0] r; r = 4'd8; for (int i=0;i<8;i++) if (x[i]) r = 4'(7-i); return r; endfunction
  for (genvar i=0;i<4;i++) begin : gx3 logic [3:0] n; assign n = lz3(ia[i]); always_comb begin x3[i] = ia[i] << n; x3[i][3:0] = x3[i][3:0] ^ n[3:0]; end end
  always_comb begin gnt6 = '0; for (int i=0;i<4;i++) if (be[i] && !(|gnt6)) gnt6[i] = 1'b1; end
  always_ff @(posedge clk) if (!rst_n) begin ptr5 <= '1; end else begin if (v & |gnt6) ptr5 <= ~((gnt6 - 1'b1) | gnt6); end
  always_comb begin x4 = '0; for (int i=0;i<4;i++) x4[0] |= x3[i] & {8{gnt6[i]}}; x4[1] ^= 8'(gnt6); end
  always_ff @(posedge clk) if (!rst_n) begin wa8 <= '0; ra9 <= '0; end else begin if (v) begin wa8 <= wa8 + 1'b1; end if (c[1]) begin ra9 <= ra9 + 1'b1; end end
  always_ff @(posedge clk) if (v) for (int i=0;i<4;i++) if (be[i]) m7[wa8][i*8+:8] <= ia[i];
  always_ff @(posedge clk) x10 <= m7[ra9];
  assign o0 = x2;
  assign o1 = x3;
  assign o2 = x4;
  assign o3 = x10;
endmodule
