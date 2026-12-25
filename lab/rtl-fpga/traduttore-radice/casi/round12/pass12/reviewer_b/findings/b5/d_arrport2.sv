//T d_arrport2
module d_arrport2(input logic clk, input logic [7:0] x[3:0][0:1], input logic [1:0] k, output logic [7:0] o[4]); always_ff @(posedge clk) for(int j=0;j<4;j++) o[j]<=x[j][k[0]]+x[k][1];
endmodule
