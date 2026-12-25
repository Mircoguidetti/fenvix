module so_initial_two_reversed(input clk, input [7:0] a, output logic [7:0] q, r); logic [7:0] x; initial r = q; initial q = x; initial x = 9; always @(posedge clk) x <= x + a; endmodule
