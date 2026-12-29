interface a02if #(parameter W = 8) (input clk); logic v, r; logic [W-1:0] d; modport m(output v, d, input r); modport s(input v, d, output r); logic [3:0] n; always_ff @(posedge clk) if (v & r) n <= n + 1; else if (n === 4'hx) n <= 0; endinterface
module a02sk #(parameter W = 8) (input clk, input rst, a02if.s i, a02if.m o);
 logic [W-1:0] b; logic full; assign i.r = ~full; assign o.v = i.v | full; assign o.d = full ? b : i.d;
 always_ff @(posedge clk) if (rst) full <= 0; else if (i.v & i.r & ~o.r) begin full <= 1; b <= i.d; end else if (o.r) full <= 0;
endmodule
module a02fifo #(parameter W = 8, D = 6) (input clk, input rst, a02if.s i, a02if.m o);
 localparam A = $clog2(D); logic [W-1:0] m [D]; logic [A-1:0] w, r; logic [A:0] c;
 assign i.r = c < D; assign o.v = c != 0; assign o.d = m[r];
 always_ff @(posedge clk) begin if (i.v & i.r) begin m[w] <= i.d; w <= w == D-1 ? '0 : w + 1'b1; end
  if (o.v & o.r) r <= r == A'(D-1) ? '0 : r + 1'b1; c <= c + (i.v & i.r) - (o.v & o.r); if (rst) {w, r, c} <= '0; end
endmodule
module a02(input clk, input rst, input v, input [11:0] d, output r, output ov, output [11:0] od, input or_, output [3:0] n);
 a02if #(12) x[4] (clk);
 assign x[0].v = v; assign x[0].d = d; assign r = x[0].r; assign ov = x[3].v; assign od = x[3].d; assign x[3].r = or_; assign n = x[1].n ^ x[2].n;
 a02sk #(12) s0(clk, rst, x[0], x[1]); a02fifo #(12) f(clk, rst, x[1], x[2]); a02sk #(12) s1(clk, rst, x[2], x[3]);
endmodule
