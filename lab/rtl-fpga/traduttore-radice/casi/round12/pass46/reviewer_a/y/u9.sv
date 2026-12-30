module u9(input clk, input [7:0] y, output logic [7:0] q);
 function automatic logic [7:0] f(input [7:0] y); f = 0; for (int i = 0, j = 7; i < j; i++, j--) begin f[i ^ 1] = y[j]; f[j ^ 1] = y[i]; end endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
