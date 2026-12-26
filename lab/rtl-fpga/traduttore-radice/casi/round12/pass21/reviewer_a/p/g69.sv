
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 wire [7:0] z; assign z=(a+b+0)>>1; assign g=z; wire [8:0] y=a+b; assign h=y[8:1];
endmodule
