
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
 task k; input [7:0] x; output [7:0] y; begin y=x; end endtask reg [7:0] y; always @* k(a,y); assign g=y; assign h=a;
endmodule
