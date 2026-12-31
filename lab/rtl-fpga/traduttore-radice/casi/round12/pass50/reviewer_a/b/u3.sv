module t(input clk, input [3:0][3:0] d, input c, output logic [7:0][3:0] o);
 function automatic logic [7:0][3:0] f(input [3:0][3:0] d, input int k); int n; f = '0; n = k; for (int i=0;i<2;i++) begin f[n] = d[i]; n = n + 3; end endfunction
 always_comb o = c ? f(d, 1) : f(d, 9);
endmodule
