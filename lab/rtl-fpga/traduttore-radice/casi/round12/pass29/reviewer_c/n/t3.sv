module t3 #(parameter int N=8)(input clk, input [N-1:0] a, output logic [N-1:0] y);
 function automatic int rev(int i); return N - 1 - i; endfunction
 for (genvar i=0;i<N;i++) begin : R assign y[rev(i)] = a[i]; end
endmodule
