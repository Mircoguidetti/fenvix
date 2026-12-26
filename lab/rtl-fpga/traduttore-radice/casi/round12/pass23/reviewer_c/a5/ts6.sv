
module ts6(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [3:0] A[4]; always_comb for(int i=0;i<4;i++) A[i]=a[i*4+:4]; always_ff @(posedge clk) y<=A.sum(); logic [3:0] z; always_comb z=A[0]+A[1]+A[2]+A[3]; always_ff @(posedge clk) e<=z; endmodule 
