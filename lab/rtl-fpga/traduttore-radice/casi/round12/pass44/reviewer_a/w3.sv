module w3(input [7:0] a, output logic [3:0][7:0] y, output [7:0] z);
 function automatic logic [7:0] f(input int k); f='0; f[k]=1'b1; endfunction
 function automatic logic [7:0] g(input int n); int i; g='0; i=0; while (i<n-3) begin g = g ^ f(i); i=i+3; end endfunction
 localparam logic [7:0] P = g(12);
 always_comb for (int i=0;i<4;i++) y[i]=f(i) & a;
 assign z = P ^ a;
endmodule
