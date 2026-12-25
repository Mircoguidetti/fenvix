module so_wire_decl_value(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] x = a; always @(posedge clk) begin q <= x; x <= x + 1; end endmodule
