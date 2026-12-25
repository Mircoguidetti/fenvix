module so_initial_wire_decl(input clk, input [7:0] a, output logic [7:0] q, x = 7); wire [7:0] w = x + 1; initial q = w; always @(posedge clk) x <= x + a; endmodule
