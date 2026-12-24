module e19_eqx_part(input clk, input [3:0] a, output reg [3:0] q); always @(posedge clk) q <= {a === 4'b1x0x, a !== 4'b1x0x, a[0] !== 1'bz, a === 4'd5};
endmodule
