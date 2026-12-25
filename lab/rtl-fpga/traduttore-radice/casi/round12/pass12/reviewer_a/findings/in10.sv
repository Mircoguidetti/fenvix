module in10(input clk, input [7:0] d, output reg [7:0] q);
 reg rst; initial begin rst = 1; rst <= 0; end
 always @(posedge clk or posedge rst) if (rst) q <= 5; else q <= q + d;
endmodule
