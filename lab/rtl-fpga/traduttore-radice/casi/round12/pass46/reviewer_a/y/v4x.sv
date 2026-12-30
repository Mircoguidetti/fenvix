module v4x(input clk, input [7:0] y, output logic [7:0] q);
 function automatic logic [7:0] f(input [7:0] y); f = 0; for (int i = 0; i < 8; i++) f[i / 1] = y[i % 8] ^ (i ** 2 > 9); endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
