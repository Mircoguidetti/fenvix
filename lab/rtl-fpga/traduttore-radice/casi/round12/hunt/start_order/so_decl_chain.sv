module so_decl_chain(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] x = 3, y = x + 1, z = y * 2; always @(posedge clk) begin q <= z; z <= y; y <= x; x <= a; end endmodule
