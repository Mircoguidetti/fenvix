module g18_const_var(input clk, input [3:0] a, output reg [7:0] q); const logic [7:0] K = 8'h3C; logic [7:0] W = 8'hC3; always @(posedge clk) q <= a ^ K ^ W; endmodule
