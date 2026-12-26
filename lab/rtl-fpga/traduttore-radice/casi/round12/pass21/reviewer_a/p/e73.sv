
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 let ad(x,y)=x+y; assign g=ad(a,b)>>4; wire [31:0] z=a+b; assign h=z>>4;
endmodule
