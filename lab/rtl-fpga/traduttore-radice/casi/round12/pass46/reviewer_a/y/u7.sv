module u7(input clk, input [7:0] y, output logic [7:0] q);
 function automatic logic [7:0] f(input [7:0] y); longint k; f = 0; for (k = 0; k < 8; k = k + 1) f[k ^ 1] = y[k]; endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
