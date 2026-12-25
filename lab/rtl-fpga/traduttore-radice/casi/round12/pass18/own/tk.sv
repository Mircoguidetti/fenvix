module tk(input clk, input [7:0] a, b, output logic [7:0] x, y, z); task t(output [7:0] p); p = a; endtask always_comb t(x); task t2(input [7:0] v, output [7:0] p); p = v; endtask always_comb t2(a, y);
 always_comb begin z = b; t(z); end endmodule
