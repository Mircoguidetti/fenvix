module ss(input [6:0] data, output [6:0] value [2]); assign value[0] = data; assign value[1] = ~data; endmodule
module ib(input clk, input [6:0] a, b, output [6:0] o0, o1, o2, o3, o4, o5, o6, o7);
 wire [6:0] d [2]; assign d[0] = a; assign d[1] = b; wire [6:0] s [1:4][2]; ss u [1:0] (.data(d), .value(s[2:3]));
 assign {o0, o1, o2, o3, o4, o5, o6, o7} = {s[1][0], s[1][1], s[2][0], s[2][1], s[3][0], s[3][1], s[4][0], s[4][1]};
endmodule
