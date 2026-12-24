module q11_eqz_ff(input clk, input oe, input [3:0] a, output reg [3:0] q); reg [3:0] bus; always @(posedge clk) begin bus <= oe ? a : 4'bz; if (bus === 4'bz) q <= 4'd1; else q <= bus; end endmodule
