module d04(input clk, input [7:0] a, output reg [7:0] o);
 wire [7:0] b = a; always @(posedge clk) o <= a / b;
endmodule
