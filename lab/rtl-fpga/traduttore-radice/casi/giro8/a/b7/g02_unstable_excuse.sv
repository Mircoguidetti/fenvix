module g02_unstable_excuse(input clk, input [7:0] i, input s, input [1023:0] v, output reg [47:0] q); always @(posedge clk) q <= s ? v[i*8 +: 48] : {47'd0, v[0] === 1'bz};
endmodule
