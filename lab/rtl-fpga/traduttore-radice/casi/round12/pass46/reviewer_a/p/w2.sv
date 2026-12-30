module w2(input clk, input [99:0] y, output logic [99:0] q);
 function automatic logic [99:0] f(input [99:0] y); logic v [100]; for (int i = 0; i < 100; i++) v[i] = 0; for (int i = 0; i < 104; i++) v[i] = y[i % 100]; for (int i = 0; i < 100; i++) f[i] = v[i]; endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
