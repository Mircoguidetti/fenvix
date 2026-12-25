module oor2(input clk, input [71:0] d, input [6:0] i, input [3:0] k, input w, output logic [71:0] y, output logic e, g);
 always_comb begin logic [71:0] r; r = d; r[i +: 4] = k; r = w ? r >> 3 : r + d; y = r; e = r == d; g = r > d; end
endmodule
