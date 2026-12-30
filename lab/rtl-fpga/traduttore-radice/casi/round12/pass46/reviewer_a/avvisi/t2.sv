module t2(input clk, input [7:0] y, output logic [7:0] q);
 function automatic logic [7:0] f(input [7:0] y); logic signed [2:0] k; f = 0; for (int i = 0; i < 8; i++) begin k = i[2:0]; f[k] = y[i]; end endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
