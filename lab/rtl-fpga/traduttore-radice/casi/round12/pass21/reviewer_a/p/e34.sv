
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 logic [7:0] y; assign y={>>3{a}}; assign g=y; assign h=a;
endmodule
