`define SZ 3
// arbiter tree of N requesters by a recursive module, with a round robin bit in each node, payload muxed on the way, grant sent back
module arb #(parameter int N = 4, W = 32) (input logic clk, rst_n, input logic [N-1:0] rq, input logic [N-1:0][W-1:0] d, input logic g, output logic [N-1:0] gn, output logic v, output logic [W-1:0] q);
  if (N == 1) begin : l assign v = rq[0], q = d[0], gn[0] = g; end else begin : t localparam int H = (N + 1) / 2; logic a, b, s, p; logic [W-1:0] x, y; arb #(H, W) u (.clk, .rst_n, .rq(rq[H-1:0]), .d(d[H-1:0]), .g(g & ~s), .gn(gn[H-1:0]), .v(a), .q(x)); arb #(N - H, W) w (.clk, .rst_n, .rq(rq[N-1:H]), .d(d[N-1:H]), .g(g & s), .gn(gn[N-1:H]), .v(b), .q(y)); assign s = b & (~a | p), v = a | b, q = s ? y : x; always_ff @(posedge clk or negedge rst_n) if (!rst_n) p <= 0; else if (g & v) p <= ~s; end
endmodule
module t30 #(parameter int N = `ifdef SZ `SZ `else 4 `endif) (input logic clk, rst_n, input logic [N-1:0] rq, input logic [N-1:0][31:0] d, input logic r, output logic [N-1:0] gn, output logic v, output logic [31:0] q); arb #(N, 32) a (.clk, .rst_n, .rq, .d, .g(r), .gn, .v, .q); endmodule
