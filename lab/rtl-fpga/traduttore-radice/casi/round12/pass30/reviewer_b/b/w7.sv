// t - clk=2
module t(input clk, input [31:0] d, output logic [3:0][11:0] m); always_ff @(posedge clk) for(int i=0;i<4;i++) m[i][11:10]<=d[2*i+:2]; endmodule
