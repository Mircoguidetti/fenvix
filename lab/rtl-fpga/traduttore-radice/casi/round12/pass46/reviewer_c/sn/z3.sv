module z3(input clk, input [8:1] a, input [0:7] b, input [2:0] i, output logic [8:1] y, output logic [0:7] z, output logic c); // vectors that begin at 1, or go up, as in old libraries
always_ff @(posedge clk) begin y <= {b[0:3], a[4:1]}; z[i] <= a[i + 1]; c <= b[7 - i]; end endmodule
