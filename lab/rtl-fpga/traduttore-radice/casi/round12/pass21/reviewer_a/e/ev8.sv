module t(input clk, c, input [7:0] a, b, output reg [31:0] g, h);
initial begin g=0; h=0; end
always_latch begin if (c) g=a; if (!c) h=g+1; end
endmodule
