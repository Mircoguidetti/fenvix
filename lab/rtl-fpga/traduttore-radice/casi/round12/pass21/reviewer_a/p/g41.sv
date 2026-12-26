
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 wire signed [95:0] p={s,s,s}; assign g=p>>>a; wire [31:0] z=a>=96?{32{s[31]}}:32'({{96{s[31]}},s,s,s}>>a); assign h=z;
endmodule
