module sv(input [6:0] data, output [6:0] value); assign value = ~data; endmodule
module ic(input clk, input [6:0] a, b, output [6:0] o0, o1, o2, o3);
 wire [6:0] d [2]; assign d[0] = a; assign d[1] = b; wire [6:0] s [1:4]; sv u [1:0] (.data(d), .value(s[2:3]));
 assign {o0, o1, o2, o3} = {s[1], s[2], s[3], s[4]};
endmodule
