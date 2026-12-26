module c8(input clk, input [15:0] u, input bit [15:0] ub, input signed [7:0] s, input [3:0] n, output e1, e2, e3, e4, e5, output [15:0] o);
logic signed [15:0] t; assign t = s >>> 2; logic [15:0] g; assign g = u + t;
assign e1 = (s inside {[-4:4]}) != (s >= -4 && s <= 4); assign e2 = !(s inside {[-4:4]}) != !(s >= -4 && s <= 4); wire [1:0] w; for (genvar i = 0; i < 2; i++) assign w[i] = s inside {[-8'sd4 * i : 8'sd4]}; assign e3 = w[1] != (s >= -4 && s <= 4); assign e4 = w[0] != (s >= 0 && s <= 4); assign e5 = (s inside {[-4:4], [8'sd100:8'sd120]} && n[0]) != (n[0] && (s >= -4 && s <= 4 || s >= 100 && s <= 120)); assign o = 0;
endmodule
