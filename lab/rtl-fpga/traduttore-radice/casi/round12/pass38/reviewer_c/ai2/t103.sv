
module t103(input logic clk, rst_n, v, input logic [3:0] c, input logic [7:0] be, input logic [7:0][11:0] ia, ib, output logic [95:0] o0, output logic [95:0] o1, output logic [95:0] o2, output logic [95:0] o3);
  logic [7:0][11:0] x1;
  logic [7:0][11:0] x2;
  logic gck3;
  logic lat4;
  logic [95:0] m5 [6];
  logic [2:0] wa6;
  logic [2:0] ra7;
  logic [7:0][11:0] x8;
  logic [7:0][11:0] x9;
  logic gck10;
  logic lat11;
  logic [7:0][11:0] x12;
  always_latch if (!clk) lat4 = v & (c[0] & ~c[3]) | c[3];
  assign gck3 = clk & lat4;
  always_ff @(posedge gck3) begin x2 <= ia; end
  assign wa6 = 3'(c); assign ra7 = 3'(be ^ {8{v}});
  always_ff @(posedge clk) if (v && wa6 < 6) for (int i=0;i<8;i++) if (be[i]) m5[wa6][i*12+:12] <= x2[i];
  assign x8 = (v && wa6 == ra7) ? ia : m5[ra7];
  always_latch if (!clk) lat11 = v & (|c[3:1]) | c[3];
  assign gck10 = clk & lat11;
  always_ff @(posedge gck10) begin x9 <= ib; end
  function automatic logic [3:0] lz12(input logic [11:0] x); logic [3:0] r; r = 4'd12; for (int i=0;i<12;i++) if (x[i]) r = 4'(11-i); return r; endfunction
  for (genvar i=0;i<8;i++) begin : gx12 logic [3:0] n; assign n = lz12(ib[i]); always_comb begin x12[i] = ib[i] << n; x12[i][3:0] = x12[i][3:0] ^ n[3:0]; end end
  assign o0 = x2;
  assign o1 = x8;
  assign o2 = x9;
  assign o3 = x12;
endmodule
