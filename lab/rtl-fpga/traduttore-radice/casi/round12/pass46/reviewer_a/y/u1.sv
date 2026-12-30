module u1(input clk, input [7:0] y, output logic [7:0] q);
 function automatic logic [7:0] f(input [7:0] y); string s; s = "ab"; for (int i = 0; i < 8; i++) begin f[i ^ 1] = y[i]; if (i == 3) s = "cd"; end endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
