
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 localparam real F=100.0; localparam int D=F*1.155; localparam [7:0] E=F/3; assign g=D*256+E; assign h=116*256+33;
endmodule
