module so_initial_two(input clk, input [7:0] a, output logic [7:0] q, r); logic [7:0] x; initial x = 9; initial q = x; initial r = q; always @(posedge clk) x <= x + a; endmodule
