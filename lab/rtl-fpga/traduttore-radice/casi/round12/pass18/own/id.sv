module sv(input [6:0] data, output [6:0] value); assign value = ~data; endmodule
module id(input clk, input [6:0] a, b, output [6:0] o0, o1, o2, o3);
 wire [6:0] d [4]; assign d[0] = a; assign d[1] = b; assign d[2] = a + b; assign d[3] = a - b; wire [6:0] s [2]; sv u [1:0] (.data(d[1:2]), .value(s));
 assign {o0, o1} = {s[0], s[1]}; assign o2 = 0; assign o3 = 0;
endmodule
