module g01_mask_excuse(input clk, input [4:0] x, input s, input b, output reg [39:0] q); always @(posedge clk) q <= s ? 4'd2 ** {1'b1, x} : {39'd0, b === 1'bz};
endmodule
