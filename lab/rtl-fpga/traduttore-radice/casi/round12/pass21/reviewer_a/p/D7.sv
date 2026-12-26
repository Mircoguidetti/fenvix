
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 reg [7:0] y; task k(input [7:0] q); begin y=a+q; end endtask always @* k(b); assign g=y; assign h=8'(a+b);
endmodule
