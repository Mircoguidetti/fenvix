module cmb(input [3:0] d, output logic [3:0] q); always_comb q = d + 1; endmodule
module a3(input clk, input [3:0] x, output [3:0] y); logic [3:0] w = 4'h9; cmb u(.d(x), .q(w)); assign y = w; endmodule
