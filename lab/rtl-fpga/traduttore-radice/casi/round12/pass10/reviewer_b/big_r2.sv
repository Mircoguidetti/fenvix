module r2 #(parameter N=512)(input clk, input [N-1:0] x, input [$clog2(N)-1:0] s, output logic [N-1:0] y); always_comb for (int i=0;i<N;i++) y[i] = x[(i+s)%N]; endmodule
