module rr #(parameter int N = 5)(input clk, rst, input [N-1:0] req, input rdy, output logic [N-1:0] gnt, output logic [$clog2(N)-1:0] idx, output logic v);
  logic [N-1:0] mask; wire [N-1:0] mr = req & mask; wire [N-1:0] g0 = req & -req, g1 = mr & (~mr + 1'b1);
  assign gnt = |mr ? g1 : g0; assign v = |req;
  always_comb begin idx = '0; for (int i = 0; i < N; i++) if (gnt[i]) idx |= $clog2(N)'(i); end
  always_ff @(posedge clk) if (rst) mask <= '1; else if (v && rdy) mask <= ~(gnt | (gnt - 1));
endmodule
module mux #(parameter int N = 5, W = 8, parameter type T = logic [W-1:0])(input T [N-1:0] d, input [N-1:0] s, output T o);
  always_comb begin o = '0; for (int i = 0; i < N; i++) o |= d[i] & {$bits(T){s[i]}}; end
endmodule
module top(input clk, rst, input [4:0] req, input [39:0] d, input rdy, output logic [7:0] q, output logic qv, output [4:0] ack, output logic [15:0] cnt [5]);
  logic [4:0] g; logic [2:0] ix; logic v; logic [7:0] o; wire go = !qv || rdy;
  rr u(.clk, .rst, .req, .rdy(go), .gnt(g), .idx(ix), .v); mux m(.d, .s(g), .o);
  assign ack = g & {5{go}};
  always_ff @(posedge clk) if (rst) begin qv <= 0; cnt <= '{default: '0}; end else if (go) begin qv <= v; if (v) begin q <= o + ix; cnt[ix] <= cnt[ix] + 1; end end
endmodule
