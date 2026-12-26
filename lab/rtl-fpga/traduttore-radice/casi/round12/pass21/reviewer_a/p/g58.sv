
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 assign g=unsigned'(byte'(a))+0; assign h=a;
endmodule
