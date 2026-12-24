module clkcat(input clk, input [7:0] d, output [2:0] w, output reg q);
 assign w = {clk, ~clk, clk}; always @(posedge clk) q <= d[0];
endmodule
