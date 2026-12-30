module v5x(input clk, input [7:0] y, output logic [7:0] q);
 function automatic logic [7:0] f(input [7:0] y); f = 0; repeat (3) for (int i = 0; i < 8; i += 2) {f[i ^ 1], f[i]} = {y[i], y[i ^ 1]} ^ f[1:0]; endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
