module d2(input clk, input [9:0] y, output logic [7:0] q);
 function automatic logic [7:0] f(input [9:0] y); logic [11:4] v; v = 0; for (int i = 0; i < 8; i++) v[i] = y[i]; f = v; endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
