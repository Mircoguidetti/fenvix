module w1(input clk, input [99:0] y, output logic [99:0] q);
 function automatic logic [99:0] f(input [99:0] y); f = 0; for (int i = 0; i < 104; i++) f[i] = y[i % 100]; endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
