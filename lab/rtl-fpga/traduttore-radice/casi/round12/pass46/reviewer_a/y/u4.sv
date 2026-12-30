module u4(input clk, input [7:0] y, output logic [7:0] q);
 function automatic logic [7:0] f(input [7:0] y); for (int i = 0; i < 8; i++) begin f[i ^ 1] = y[i]; $display("%d", i); assert (i < 9); end endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
