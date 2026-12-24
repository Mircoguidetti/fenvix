//C clk=2
module a_clkdata(input clk, input [3:0] d, output y, output reg [3:0] q, output reg [3:0] n);
 assign y = clk ^ d[0]; always @(posedge clk) q <= d; always @(negedge clk) n <= q;
endmodule
