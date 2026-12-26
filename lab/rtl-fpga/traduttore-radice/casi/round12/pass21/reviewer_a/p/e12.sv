
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 assign g=a+'1; assign h=a+32'hffffffff;
endmodule
