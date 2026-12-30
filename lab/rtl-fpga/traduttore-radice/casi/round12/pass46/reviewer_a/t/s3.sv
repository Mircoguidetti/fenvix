module s3(input clk, input [7:0] y, input [1023:0] x, output logic [7:0] q, output logic [1023:0] c);
 function automatic logic [7:0] f(input [7:0] y); f = 0; for (int i = 0; i < 8; i++) f[i ^ 1] = y[7 - i]; endfunction
 function automatic logic [1023:0] g(input [1023:0] x); int n; logic [1023:0] t; t = x; n = 0; for (int r = 0; r < 64; r++) for (int i = 0; i < 1024; i++) begin n = (n * 5 + i * 3 + r) & 1023; t[n] = t[i] ^ x[(n + i) % 1024]; n = n ^ (i >> 2) ^ r; n = n + (r > 3 ? i : r); end return t; endfunction
 always_ff @(posedge clk) begin q <= f(y); end
 initial c = g(1024'h12345);
endmodule
