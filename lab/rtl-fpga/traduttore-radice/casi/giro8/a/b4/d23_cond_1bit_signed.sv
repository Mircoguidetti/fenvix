module d23_cond_1bit_signed(input clk, input a, input signed b, input [7:0] c, output reg [7:0] q, r, s); always @(posedge clk) begin q <= a ? 1'sb1 : c; r <= b; s <= a ? 1'sb1 : b; end
endmodule
