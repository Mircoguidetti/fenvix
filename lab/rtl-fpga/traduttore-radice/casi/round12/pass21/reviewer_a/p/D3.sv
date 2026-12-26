
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 reg [7:0] y; function [7:0] f(input z); f=a; endfunction always @* y=f(1); assign g=y; assign h=a;
endmodule
