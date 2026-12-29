module f3(input logic clk, input logic [3:0] c, d, output logic [3:0] q); logic en, g; always_ff @(posedge clk) begin en <= c[0]; g <= c[1]; end always_ff @(posedge g iff en) q <= d; endmodule
