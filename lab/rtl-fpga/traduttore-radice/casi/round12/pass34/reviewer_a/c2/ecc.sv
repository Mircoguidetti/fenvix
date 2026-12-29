module t(input [15:0] d, input [21:0] flip, output [15:0] q, output se, de);
 function automatic [20:0] enc(input [15:0] x); int k; enc = 0; k = 0; for (int i=1;i<=21;i++) if ((i & (i-1)) != 0) begin enc[i-1] = x[k]; k++; end for (int p=0;p<5;p++) for (int i=1;i<=21;i++) if (i[p] && i != (1<<p)) enc[(1<<p)-1] ^= enc[i-1]; endfunction
 wire [20:0] e = enc(d); wire [21:0] c = {^e, e} ^ flip; logic [4:0] s; logic [20:0] f; always_comb begin s = 0; for (int i=1;i<=21;i++) if (c[i-1]) s ^= 5'(i); f = c[20:0]; if (s != 0 && ^c && s <= 21) f[s-1] = ~f[s-1]; end
 assign se = ^c, de = s != 0 && !(^c); assign q = {f[20], f[19], f[18], f[17], f[16], f[14:8], f[6:4], f[2]};
endmodule
