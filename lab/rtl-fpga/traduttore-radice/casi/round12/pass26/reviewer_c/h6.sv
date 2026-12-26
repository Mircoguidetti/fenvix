module h6(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
logic [7:0] x, y, z; always_comb begin x = y ^ a; end always_comb y = b & {8{a[0]}}; always_comb z = x + y; always_ff @(posedge clk) begin q <= z; r <= q; end always @(negedge clk) s = z - r;
endmodule
