//C clk=2
module b_twoedge2(input clk, input a, input b, input [3:0] d, output reg [3:0] q); always @(posedge a or posedge b) if (a) q <= d; else q <= ~d; endmodule
