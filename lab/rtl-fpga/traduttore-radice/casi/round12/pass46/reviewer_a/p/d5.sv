module d5(input clk, input [9:0] y, output logic [7:0] q);
 function automatic int k0(int i); return i + 3; endfunction
 function automatic logic [7:0] f(input [9:0] y); f = 0; for (int i = 0; i < 6; i++) begin f[(i > 3 ? k0(i) : i)] = y[i]; end endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
