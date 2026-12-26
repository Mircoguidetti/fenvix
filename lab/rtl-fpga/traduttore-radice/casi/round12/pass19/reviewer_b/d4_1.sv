
module kid3(output signed [3:0] o, input [3:0] i); assign o = i; endmodule
module t_out2(input clk, input [3:0] a, output [7:0] y1, e1, output [15:0] y2, e2); wire [7:0] w; kid3 k(.o(w), .i(a)); assign y1 = w; assign e1 = {{4{a[3]}}, a}; wire [15:0] v; kid3 k2(.o(v[7:0]), .i(a)); assign v[15:8] = 0; assign y2 = v; assign e2 = {8'b0, {4{a[3]}}, a}; endmodule
