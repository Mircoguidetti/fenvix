 module m(input [7:0] x, output [7:0] y); assign y=x; endmodule 
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 wire signed [31:0] z; m u(.x(a),.y(z)); assign g=z; assign h=a;
endmodule
