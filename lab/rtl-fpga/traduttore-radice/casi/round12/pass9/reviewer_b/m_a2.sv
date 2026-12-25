module sub(input clk, input [3:0] a, output logic [3:0] q); logic [3:0] hid; always_ff @(posedge clk) begin hid <= a; q <= hid + 1; end endmodule
module mon(input clk, input [3:0] h, output logic [7:0] n); always_ff @(posedge clk) if (h == 4'd3) n <= n + 1; endmodule
module t(input clk, input [3:0] a, output [3:0] q, r, output [7:0] n, input [1:0] s, output logic [3:0] z);
  sub u[1:0](.clk(clk), .a({a, ~a}), .q({q, r})); bind sub mon m_i(.clk(clk), .h(hid), .n()); assign n = u[1].m_i.n;
  let mx(x, y) = x > y ? x : y; always_comb z = mx(u[0].hid, u[1].hid) ^ 4'(s);
endmodule
