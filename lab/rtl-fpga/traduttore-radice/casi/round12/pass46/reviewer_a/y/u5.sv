module u5(input clk, input [7:0] y, output logic [7:0] q);
 function automatic logic [7:0] f(input [7:0] y); int k; k = 0; f = 0; while (1) begin f[k ^ 1] = y[k]; k++; if (k == 8) break; end endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
