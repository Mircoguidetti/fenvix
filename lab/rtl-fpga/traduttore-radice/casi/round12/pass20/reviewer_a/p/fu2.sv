
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
function automatic void f(input [7:0] x, output [7:0] y, z); y = x + 1; z = x - 1; endfunction logic [7:0] m, n; always_comb f(a, m, n); assign o = {m, n}; assign e = {8'(a + 1), 8'(a - 1)};
endmodule
