module r15_bool_int(input clk, input [31:0] a, output reg [7:0] q); always @(posedge clk) q <= (a > 0) + (a == 0) + !a + (a ? 2 : 3) + (a[3:0] == 5) * 4; endmodule
