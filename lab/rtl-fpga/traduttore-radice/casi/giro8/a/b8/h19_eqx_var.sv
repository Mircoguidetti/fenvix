module h19_eqx_var(input clk, input [3:0] a, b, output reg [2:0] q); always @(posedge clk) q <= {a === b, a !== b, (a & b) === 4'd0}; endmodule
