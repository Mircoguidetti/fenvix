module c2(input clk, input [15:0] u, input bit [15:0] ub, input signed [7:0] s, input [3:0] n, output e1, e2, e3, e4, e5, output [15:0] o);
logic signed [15:0] t; assign t = s >>> 2; logic [15:0] g; assign g = u + t;
let ad(a, b) = a + 16'(b >>> 2); assign e1 = ad(u, s) != g; let ge(a, b) = (a + 16'(b >>> 2)) > 16'd700; assign e2 = ge(u, s) != (g > 700); function automatic [15:0] f(input [15:0] x, input [15:0] y = u + 16'(s >>> 2)); return x ^ y; endfunction assign e3 = f(u) != (u ^ g); logic [15:0] a [2]; assign a = '{u + 16'(s >>> 2), 16'd1}; assign e4 = a[0] != g; logic [15:0] h; always_comb begin h = u; h = h + 16'(s >>> 2); h -= 16'(s >>> 2); h ^= u + 16'(s >>> 2); end assign e5 = h != (u ^ g); assign o = 0;
endmodule
