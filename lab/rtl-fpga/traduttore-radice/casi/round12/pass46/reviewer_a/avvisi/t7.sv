module t7(input clk, input [9:0] y, input c, output logic [7:0] q);
 function automatic logic [7:0] f(input [9:0] y, input c); int k; k = 0; f = 0; for (int i = 0; i < 10; i++) begin if (c && y[k++]) f[0] = 1; else f[7] = 0; f[k] = y[i]; end endfunction
 always_ff @(posedge clk) q <= f(y, c);
endmodule
