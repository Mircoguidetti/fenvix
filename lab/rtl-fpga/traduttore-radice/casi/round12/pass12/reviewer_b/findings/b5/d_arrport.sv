//T d_arrport
module d_arrport(input logic clk, input logic [7:0] x[4], input logic [1:0] k, output logic [7:0] o[2], output logic [7:0] q); assign o[0]=x[k]; assign o[1]=x[3]; always_ff @(posedge clk) q<=x[k^1];
endmodule
