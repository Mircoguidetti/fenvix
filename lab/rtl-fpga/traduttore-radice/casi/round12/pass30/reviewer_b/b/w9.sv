// t - clk=2
module t(input clk, input [31:0] d, output logic [2:0][7:0] m, output logic [2:0] p); always_ff @(posedge clk) for(int i=0;i<3;i++) m[i]<=d[8*i+:8]; always_comb for(int i=0;i<3;i++) p[i]=m[i][7]; endmodule
