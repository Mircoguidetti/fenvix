
module t1032(input logic clk, rst_n, v, input logic [3:0] c, input logic [11:0] be, input logic [11:0][23:0] ia, ib, output logic [287:0] o0, output logic [287:0] o1, output logic [287:0] o2, output logic [287:0] o3);
  logic [15:0][287:0] m1;
  logic [3:0] wa2;
  logic [3:0] ra3;
  logic [11:0][23:0] x4;
  logic [11:0][23:0] x5;
  logic [11:0][23:0] x6;
  logic [11:0][23:0] x7;
  assign wa2 = 4'(c); assign ra3 = 4'(be ^ {12{v}});
  always_ff @(posedge clk) if (v) for (int i=0;i<12;i++) if (be[i]) m1[wa2][i*24+:24] <= ib[i];
  always_ff @(posedge clk) x4 <= m1[ra3];
  always_ff @(posedge clk) begin for (int i=0;i<12;i++) if (be[i]) x5[i] <= x4[i]; end
  function automatic logic [4:0] lz6(input logic [23:0] x); logic [4:0] r; r = 5'd24; for (int i=0;i<24;i++) if (x[i]) r = 5'(23-i); return r; endfunction
  for (genvar i=0;i<12;i++) begin : gx6 logic [4:0] n; assign n = lz6(x5[i]); always_comb begin x6[i] = x5[i] << n; x6[i][4:0] = x6[i][4:0] ^ n[4:0]; end end
  function automatic logic [4:0] lz7(input logic [23:0] x); logic [4:0] r; r = '0; for (int i=23;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<12;i++) begin : gx7 logic [4:0] n; assign n = lz7(x4[i]); always_comb begin x7[i] = x4[i] << n; x7[i][4:0] = x7[i][4:0] ^ n[4:0]; end end
  assign o0 = x4;
  assign o1 = x5;
  assign o2 = x6;
  assign o3 = x7;
endmodule
