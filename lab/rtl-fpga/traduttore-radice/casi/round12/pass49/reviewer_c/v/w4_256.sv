//C w4 clk=2
module w4 #(parameter N = 256, L = $clog2(N))(input clk, input [N-1:0][7:0] d, o, input [L-1:0] sh, output logic [N-1:0][7:0] f); always_ff @(posedge clk) f <= (N*8)'({d, o} >> (8 * sh)); endmodule
