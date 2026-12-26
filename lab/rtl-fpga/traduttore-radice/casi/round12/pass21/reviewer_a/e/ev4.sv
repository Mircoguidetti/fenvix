module t(input clk, c, input [7:0] a, b, output reg [31:0] g, h);
initial begin g=0; h=0; end
always @(a[3:0]) g=g+1; always @* h=a[3:0];
endmodule
