module q(input clk, input en, input [3:0] d, output reg [3:0] y);
 always @(clk) y <= d;
endmodule
