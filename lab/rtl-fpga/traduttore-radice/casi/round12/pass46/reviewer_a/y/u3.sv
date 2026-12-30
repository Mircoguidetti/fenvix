module u3(input clk, input [7:0] y, output logic [7:0] q);
 function automatic logic [7:0] f(input [7:0] y); int a [4]; for (int i = 0; i < 4; i++) a[i] = i * 2; for (int i = 0; i < 4; i++) f[a[i] ^ 1] = y[i]; endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
