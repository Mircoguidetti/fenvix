
module t131(input logic clk, clk2, rst_n, v, input logic [3:0] c, input logic [3:0] be, input logic [3:0][7:0] ia, ib, output logic [31:0] o0, output logic [31:0] o1, output logic [31:0] o2, output logic [31:0] o3, output logic [31:0] o4);
  logic [3:0][7:0] x1;
  logic [3:0][7:0] x2;
  logic [2:0] sy3;
  logic tg4;
  logic [3:0][7:0] h5;
  logic [3:0][7:0] x6;
  logic [3:0] ptr7;
  logic [3:0] gnt8;
  logic [3:0][7:0] x9;
  logic [3:0][7:0] x10;
  logic [3:0] ptr11;
  logic [3:0] gnt12;
  for (genvar i=0;i<4;i++) begin : gx1 assign x1[i] = (|c[3:1]) ? 8'(ib[i] >>> ia[i][2:0]) : ((c > 4'd9) ? 8'(ib[i] * ia[i]) : 8'(16'(ib[i]) * 16'(ia[i]) >>> 2)); end
  always_ff @(posedge clk) if (v) begin tg4 <= ~tg4; h5 <= ia; end
  always_ff @(posedge clk2) begin sy3 <= {sy3[1:0], tg4}; if (sy3[2]^sy3[1]) x2 <= h5; end
  always_comb begin gnt8 = '0; for (int i=0;i<4;i++) if (be[i] && !(|gnt8)) gnt8[i] = 1'b1; end
  always_ff @(posedge clk) begin if (v & |gnt8) ptr7 <= ~((gnt8 - 1'b1) | gnt8); end
  always_comb begin x6 = '0; for (int i=0;i<4;i++) x6[0] |= x1[i] & {8{gnt8[i]}}; x6[1] ^= 8'(gnt8); end
  function automatic logic [3:0] lz9(input logic [7:0] x); logic [3:0] r; r = '0; for (int i=7;i>=0;i--) begin if (x[i]) return r; r = r + 1'b1; end return r; endfunction
  for (genvar i=0;i<4;i++) begin : gx9 logic [3:0] n; assign n = lz9(x1[i]); always_comb begin x9[i] = x1[i] << n; x9[i][3:0] = x9[i][3:0] ^ n[3:0]; end end
  assign gnt12 = |(be & ptr11) ? (be & ptr11) & -(be & ptr11) : be & -be;
  always_ff @(posedge clk) begin if (v & |gnt12) ptr11 <= ~((gnt12 - 1'b1) | gnt12); end
  always_comb begin x10 = '0; for (int i=0;i<4;i++) x10[0] |= ia[i] & {8{gnt12[i]}}; x10[1] ^= 8'(gnt12); end
  assign o0 = x1;
  assign o1 = x2;
  assign o2 = x6;
  assign o3 = x9;
  assign o4 = x10;
endmodule
