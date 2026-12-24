module m16_sign_ext_forms(input clk, input [11:0] i, output reg [31:0] q, r, s); always @(posedge clk) begin q <= {{20{i[11]}}, i}; r <= $signed(i); s <= 32'(signed'(i[7:0])); end endmodule
