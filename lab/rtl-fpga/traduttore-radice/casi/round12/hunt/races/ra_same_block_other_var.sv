module ra_same_block_other_var(input clk, input [7:0] a, output logic [7:0] q, x, y); always @(posedge clk) begin x = a; y = x + 1; q <= y; end endmodule
