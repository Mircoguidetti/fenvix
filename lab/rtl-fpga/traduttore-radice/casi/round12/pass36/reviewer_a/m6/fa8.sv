module fa8(input logic clk, input logic [31:0] v, output logic [7:0] q[4]); always_ff @(posedge clk) for (int i=0;i<4;i++) q[i]<=v[31-8*i -: 8]; endmodule
