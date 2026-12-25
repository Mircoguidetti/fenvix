module ra_other_block_wire(input clk, input [7:0] a, output logic [7:0] q); logic [7:0] x; wire [7:0] w = x + 1; always @(posedge clk) x = a; always @(posedge clk) q <= w; endmodule
