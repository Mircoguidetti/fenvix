module d4(input clk, input [15:0] u, input bit [15:0] ub, input signed [7:0] s, input [3:0] n, output e1, e2, e3, e4, e5, output [15:0] o);
logic signed [15:0] t; assign t = s >>> 2; bit [15:0] g; assign g = u + t;
logic [15:0] a [2]; always_comb begin a[0] = u + 16'(s >>> 2); a[1] = 3; end logic [15:0] mx [$]; task automatic tk(input [15:0] i, output [15:0] j); j = i; endtask logic [15:0] k; always_comb tk(u + 16'(s >>> 2), k); assign e1 = k != g; assign e2 = (a.sum() with (16'(item + 16'(s >>> 2)))) != 16'(g + t + 3 + t); assign {e3,e4,e5} = 0; assign o = 0;
endmodule
