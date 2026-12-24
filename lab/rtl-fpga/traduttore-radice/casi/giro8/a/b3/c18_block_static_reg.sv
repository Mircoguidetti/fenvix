module c18_block_static_reg(input clk, input s, input [3:0] a, output reg [3:0] q); always_ff @(posedge clk) begin : b logic [3:0] t; if (s) t = a; q <= t; end
endmodule
