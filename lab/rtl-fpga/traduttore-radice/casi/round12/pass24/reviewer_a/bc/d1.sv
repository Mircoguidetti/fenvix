module d1(input clk, input [15:0] u, input bit [15:0] ub, input signed [7:0] s, input [3:0] n, output e1, e2, e3, e4, e5, output [15:0] o);
logic signed [15:0] t; assign t = s >>> 2; bit [15:0] g; assign g = u + t;
logic q; always_comb case (ub) inside u + 16'(s >>> 2): q = 1; [16'd9 : u + 16'(s >>> 2)]: q = 1; default: q = 0; endcase assign e1 = q != (ub == g || ub >= 9 && ub <= g); assign {e2,e3,e4,e5} = 0; assign o = 0;
endmodule
