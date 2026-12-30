module u6(input clk, input [7:0] y, output logic [7:0] q);
 function automatic logic [7:0] f(input [7:0] y); int k; k = 7; f = 0; do begin f[k ^ 1] = y[k]; if (k == 0) return f; k--; end while (k >= 0); endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
