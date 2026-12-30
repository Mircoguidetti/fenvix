module v2x(input clk, input [7:0] y, output logic [7:0] q);
 function automatic logic [7:0] f(input [7:0] y); f = 0; for (int i = 0; i < 8; i++) unique case (i) 0, 1, 2: f[i ^ 1] = y[0]; default: f[i ^ 1] = y[i]; endcase endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
