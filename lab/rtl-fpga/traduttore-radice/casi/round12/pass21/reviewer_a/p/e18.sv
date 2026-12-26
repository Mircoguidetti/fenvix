
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 wire signed [7:0] x=a,y=b; assign g=x[7:0]<y; assign h=a<b;
endmodule
