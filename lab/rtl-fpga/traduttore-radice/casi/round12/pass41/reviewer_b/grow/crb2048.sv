module crb2048(input logic clk, input logic [2047:0] d, output logic [31:0] c); logic [31:0] n; always_comb begin n = c; for (int i=0;i<2048;i++) for (int k=0;k<1;k++) begin automatic logic fb = n[31] ^ d[i]; for (int b=31;b>0;b--) n[b] = n[b-1] ^ (fb & (32'h04C11DB7 >> b) & 1'b1); n[0] = fb; end end always_ff @(posedge clk) c <= n;
endmodule
