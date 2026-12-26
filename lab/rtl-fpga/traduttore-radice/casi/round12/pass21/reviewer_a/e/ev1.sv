module t(input clk, c, input [7:0] a, b, output reg [31:0] g, h);
initial begin g=0; h=0; end
always @(a) g=a+b; always @(b) h=a-b;
endmodule
