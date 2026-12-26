// t - clk=2
module t(input clk,input [1023:0] a,output logic [10:0] n); always_comb begin n=0; for(int i=0;i<1024;i++) n+=11'(a[i]); end endmodule