module so_initial_wire(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] x; wire [7:0] w = x + 1; initial begin x = 5; q = w; end always @(posedge clk) x <= x + a; endmodule
