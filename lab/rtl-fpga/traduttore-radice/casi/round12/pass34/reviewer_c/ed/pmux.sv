module t(input clk, input [3:0] a, b, input en, output reg [7:0] q, output [7:0] w);
wire [3:0] c = a; always @(posedge c[en]) q <= q+1;
endmodule
