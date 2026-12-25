module e04u #(parameter N = 8)(input clk, input [7:0] a, output reg [7:0] y);
 always @(posedge clk) y <= {a[0], a[6:0]} / {a[N], a[6:0]};
endmodule
module e04(input clk, input [7:0] a, b, output [7:0] y, z);
 e04u #(0) one (.clk(clk), .a(a), .y(y));
 e04u #(1) two (.clk(clk), .a(b), .y(z));
endmodule
