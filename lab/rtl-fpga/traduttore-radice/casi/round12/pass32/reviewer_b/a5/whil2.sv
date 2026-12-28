module whil2(input clk, input [15:0] x, output logic [4:0] n); always_comb begin n=0; for(int i=0;i<16&&!x[i];i++) n=i+1; end endmodule
