// recursive modules, instance arrays with slices, outputs into concatenations and struct fields, upward references, bind, package variables
package gp; logic [7:0] shared; parameter int T [4] = '{3, 1, 4, 1}; endpackage
module tree #(parameter N = 7, W = 8) (input logic [N-1:0][W-1:0] x, output logic [W+$clog2(N)-1:0] s);
  if (N == 1) begin : l assign s = x[0]; end else begin : r localparam A = N / 2; wire [W+$clog2(N-A)-1:0] h; if (A > 1) begin : g wire [W+$clog2(A)-1:0] lo; tree #(A, W) t(x[A-1:0], lo); assign s = lo + h; end else begin : g assign s = x[0] + h; end tree #(N-A, W) u(x[N-1:A], h); end
endmodule
module fa (input a, b, c, output s, co); assign {co, s} = a + b + c; endmodule
module prb (input logic [3:0] v, input logic clk); logic [3:0] mx; always_ff @(posedge clk) if (v > mx) mx <= v; endmodule
module leaf (input logic clk, output logic [3:0] q); always_ff @(posedge clk) q <= q + f01.inc + gp::shared[3:0]; endmodule
bind leaf prb pp (.v(q), .clk(clk));
module f01 #(parameter N = 7) (input logic clk, input logic [N-1:0][7:0] x, input logic [7:0] a, b, input logic ci, output logic [10:0] s, output logic [8:0] sum, output logic [3:0] q, m, output logic [7:0] t);
  logic [3:0] inc; assign inc = a[3:0]; always_ff @(posedge clk) gp::shared <= b; struct packed {logic co; logic [7:0] r;} st; wire [8:0] c; assign c[0] = ci;
  tree #(N) u(x, s); fa f [7:0] (.a, .b, .c(c[7:0]), .s(st.r), .co({st.co, c[7:1]})); assign c[8] = st.co, sum = st;
  leaf l (clk, q); assign m = l.pp.mx; for (genvar i = 0; i < 4; i++) assign t[2*i +: 2] = 2'(gp::T[i]) ^ a[i +: 2];
endmodule
