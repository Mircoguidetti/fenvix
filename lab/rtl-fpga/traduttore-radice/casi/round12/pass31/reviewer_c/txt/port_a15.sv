//C clk=2
module c1(input clk, inout wire [3:0] p, input logic [3:0] e = 4'd9, output logic [3:0] q); function automatic [3:0] f(); return e; endfunction initial q = f(); always_ff @(posedge clk) q <= q + 1; endmodule
module t(input clk, input a, output [3:0] y); logic [3:0] z = 1; c1 u0(clk, , z, y); always_ff @(posedge clk) z <= 3; endmodule
