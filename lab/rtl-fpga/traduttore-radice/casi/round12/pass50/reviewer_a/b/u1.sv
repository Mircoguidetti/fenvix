module t(input clk, input [3:0][3:0] d, output logic [7:0][3:0] o);
 function automatic logic [7:0][3:0] f(input [3:0][3:0] d); int n; f = '0; n = 1; for (int i=0;i<3;i++) begin f[n] = d[i]; n = n + 8; end endfunction
 assign o = f(d);
endmodule
