module c1(input clk, input [15:0] u, input bit [15:0] ub, input signed [7:0] s, input [3:0] n, output e1, e2, e3, e4, e5, output [15:0] o);
logic signed [15:0] t; assign t = s >>> 2; logic [15:0] g; assign g = u + t;
assign e1 = ((u + 16'(s >>> 2)) inside {[16'd500:16'd20000]}) != (g >= 500 && g <= 20000); assign e2 = ((u + 16'(s >>> 2)) inside {16'd5, [16'h8000:16'hffff]}) != (g >= 16'h8000 || g == 5); logic q; always_comb case (u + 16'(s >>> 2)) inside [16'd500:16'd20000]: q = 1; default: q = 0; endcase assign e3 = q != (g >= 500 && g <= 20000); assign e4 = (u inside {[u + 16'(s >>> 2) : 16'hffff]}) != (u >= g); assign e5 = 0; assign o = 0;
endmodule
