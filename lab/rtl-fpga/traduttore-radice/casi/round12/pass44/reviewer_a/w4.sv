module w4(input [7:0] a, output logic [3:0][7:0] y, output [7:0] z);
 function automatic logic [3:0] f(input int k); logic [7:0] t; t=8'hA5; f = t[k -: 4]; endfunction
 function automatic logic [7:0] g(input int n); int i; g='0; i=0; while (i<n) begin g = {g[3:0],f(i)}; i=i+3; end endfunction
 localparam logic [7:0] P = g(6);
 always_comb for (int i=3;i<7;i++) y[i-3]={4'd0,f(i)} & a;
 assign z = P ^ a;
endmodule
