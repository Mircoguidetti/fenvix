module e7(input clk, input [9:0] y, output logic [7:0] q);
 function automatic logic [7:0] f(input [9:0] y); int k; k = 0; f = 0; for (int i = 0; i < 10; i++) begin if (y[k++]) f[k - 1] = 1; end endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
