module t6(input clk, input [9:0] y, output logic [7:0] q);
 function automatic logic step(inout int k); k = k + 1; return k != 4; endfunction
 function automatic logic [7:0] f(input [9:0] y); int k; k = 0; f = 0; for (int i = 0; i < 10; i++) if (step(k)) f[k] = y[i]; endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
