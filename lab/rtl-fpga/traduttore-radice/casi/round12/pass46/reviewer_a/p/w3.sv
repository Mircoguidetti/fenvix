module w3(input clk, input [5:0] y, output logic [5:0] q);
 function automatic logic [5:0] f(input [5:0] y); f = 0; for (int i = 0; i < 8; i++) f[i] = y[i % 6]; endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
