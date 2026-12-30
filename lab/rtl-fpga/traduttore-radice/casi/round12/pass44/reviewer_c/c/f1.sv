// configurable datapath: table of structs as localparam, nested generate, compressors, transposer, repeat/do-while, descending & ascending ranges, streaming
package cfg_pkg;
  typedef struct packed { int unsigned w; logic sg; logic [3:0] lat; int off; } lane_cfg_t;
  localparam int NL = 4;
  localparam lane_cfg_t [0:NL-1] CFG = '{'{w: 8, sg: 1'b1, lat: 1, off: 0}, '{w: 12, sg: 1'b0, lat: 2, off: 8}, '{w: 5, sg: 1'b1, lat: 0, off: 20}, '{w: 16, sg: 1'b1, lat: 3, off: 25}};
  function automatic int total(); int s; s = 0; for (int i = 0; i < NL; i++) s += int'(CFG[i].w); return s; endfunction
  localparam int TW = total();
  function automatic int maxlat(); maxlat = 0; foreach (CFG[i]) if (int'(CFG[i].lat) > maxlat) maxlat = int'(CFG[i].lat); endfunction
endpackage
module csa #(parameter int W = 24) (input logic [W-1:0] a, b, c, output logic [W-1:0] s, k); assign s = a ^ b ^ c; assign k = {a[W-2:0] & b[W-2:0] | a[W-2:0] & c[W-2:0] | b[W-2:0] & c[W-2:0], 1'b0}; endmodule
module dly #(parameter int N = 1, W = 1) (input logic clk, input logic [W-1:0] d, output logic [W-1:0] q);
  if (N == 0) assign q = d; else if (N == 1) begin always_ff @(posedge clk) q <= d; end else begin logic [W-1:0] t; dly #(N-1, W) u (.clk, .d(d), .q(t)); always_ff @(posedge clk) q <= t; end endmodule
module f1 import cfg_pkg::*; (input logic clk, input logic [TW-1:0] din, input logic [0:3] sg_inv, input logic v, tr_we, input logic [1:0] tr_a, output logic signed [23:0] sum, output logic vo, output logic [3:0][3:0][7:0] tq, output logic [7:0] rows [4], output logic [0:15] rev, output logic [31:0] swp, output logic [4:0] pc);
  logic signed [23:0] ext [NL]; localparam int ML = maxlat();
  for (genvar i = 0; i < NL; i++) begin : g localparam lane_cfg_t C = CFG[i]; logic [C.w-1:0] r, q; assign r = din[C.off +: C.w]; dly #(ML - int'(C.lat), C.w) u (.clk, .d(r), .q);
    if (C.sg) begin : s always_comb ext[i] = sg_inv[i] ? -24'(signed'(q)) : 24'(signed'(q)); end else begin : us assign ext[i] = 24'(q) ^ {24{sg_inv[i]}}; end end
  logic [23:0] s0, k0, s1, k1; csa u0 (ext[0], ext[1], ext[2], s0, k0); csa u1 (.a(s0), .b(k0), .c(ext[3]), .s(s1), .k(k1));
  always_ff @(posedge clk) sum <= s1 + k1; dly #(ML + 1) uv (.clk, .d(v), .q(vo));
  logic [3:0][3:0][7:0] tm; logic dir; logic [1:0] tc; logic [31:0] row; assign row = din[31:0];
  always_ff @(posedge clk) if (tr_we) begin for (int j = 0; j < $size(tm); j++) if (dir) tm[j][tr_a] <= row[8*j +: 8]; else tm[tr_a][j] <= row[8*j +: 8]; tc <= tc + 1; if (&tc) dir <= !dir; end
  always_comb for (int i = $low(tq); i <= $high(tq); i++) for (int j = 0; j < 4; j++) tq[i][j] = tm[j][i];
  always_comb begin rows = '{default: '0}; rows[tr_a] = tm[tr_a][3]; end
  assign rev = {<<{din[15:0]}}; assign swp = {<<8{din[31:0]}};
  always_comb begin automatic logic [15:0] t = din[15:0]; automatic int n = 0; pc = '0; repeat (16) begin pc += 5'(t[0]); t >>= 1; end n = 0; do begin if (din[n]) pc ^= 5'(n); n++; end while (n < 4); end
endmodule
