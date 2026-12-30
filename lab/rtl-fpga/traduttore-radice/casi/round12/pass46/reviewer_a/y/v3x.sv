module v3x(input clk, input [7:0] y, output logic [7:0] q);
 function automatic logic [7:0] f(input [7:0] y); logic [2:0][7:0] t; t = 0; for (int i = 0; i < 3; i++) for (int j = 0; j < 8; j++) t[2 - i][j ^ i] = y[j]; f = t[0] ^ t[1] ^ t[2]; endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
