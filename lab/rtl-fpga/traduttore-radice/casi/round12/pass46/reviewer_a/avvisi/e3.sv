module e3(input clk, input [9:0] y, output logic [7:0] q);
 function automatic logic [7:0] f(input [9:0] y); int k; k = 0; f = 0; repeat (9) begin f[k] = y[k]; if (++k == 20) k = 0; end endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
