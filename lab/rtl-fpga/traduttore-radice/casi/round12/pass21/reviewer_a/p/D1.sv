
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 reg [7:0] y; task k; begin y=a; end endtask always @* k; assign g=y; assign h=a;
endmodule
