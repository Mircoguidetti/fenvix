module latin1(input clk, input [3:0] a, output reg [3:0] q); // © 2020 Università
always @(posedge clk) q <= a + 1;
endmodule
