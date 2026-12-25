module ra_other_block_wire_clock2(input clk, ck2, input [7:0] a, output logic [7:0] q); logic [7:0] x; wire [7:0] w = x + 1; always @(posedge clk) x <= a; always @(posedge ck2) q <= w; endmodule
