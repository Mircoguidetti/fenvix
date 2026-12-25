module h2(input clk, input [3:0] a, output logic [3:0] q, z); always_ff @(posedge clk) begin static logic [3:0] t = 3; t = t + a; q <= t; end
 function static [3:0] f(input [3:0] x); static logic [3:0] c = 1; c = c + x; return c; endfunction always_ff @(posedge clk) z <= f(a); endmodule
