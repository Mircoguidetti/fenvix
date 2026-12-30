module k23(input clk, input [7:0] d, input we, input [9:0] a, output logic [7:0] q); // real parameters and $ceil, $clog2, $bits
parameter real F = 1.5; localparam int DEPTH = $rtoi(F * 600); logic [7:0] m [DEPTH]; always_ff @(posedge clk) if (a < DEPTH) begin if (we) m[a] <= d; q <= m[a]; end endmodule
