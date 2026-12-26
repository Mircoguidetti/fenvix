
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 wire signed [3:0] p=a[3:0]; assign g=p*4'd3; assign h=a[3:0]*32'd3;
endmodule
