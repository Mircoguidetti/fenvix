// signals that never change in lists
module s5(input clk, input a, input [3:0] d, output logic [3:0] y, output logic [3:0] n, output logic [3:0] m);
 wire w = a & ~a; wire c = 1'b1; always @(w) y = 4'h7; always @(w or d) n = d ^ {4{w}}; always @(c, a) m = {c,a,d[1:0]};
endmodule
