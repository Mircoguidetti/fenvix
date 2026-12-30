module d4(input clk, input [9:0] y, output logic [7:0] q);
 function automatic logic [7:0] f(input [9:0] y); logic v [8]; logic signed [2:0] k; for (int i = 0; i < 8; i++) v[i] = 0; for (int i = 0; i < 8; i++) begin k = i[2:0]; v[k] = y[i]; end for (int i = 0; i < 8; i++) f[i] = v[i]; endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
