module h9(input clk, input [31:0] a, b, output logic [31:0] q, r, s);
always_ff @(posedge clk) begin logic [63:0] p; p = 64'(a) * b; q <= p[63:32]; r <= p[31:0] / (b | 1); s <= $signed(a) / $signed({b[31:1], 1'b1}); end
endmodule
