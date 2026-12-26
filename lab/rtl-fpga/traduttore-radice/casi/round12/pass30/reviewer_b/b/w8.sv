// t - clk=2
module t(input clk, input [31:0] d, output logic [3:0][7:0] m); always_ff @(posedge clk) for(int i=0;i<4;i++) m[i][7:4]<=d[4*i+:4]; endmodule
