module g3(input clk, input [7:0] d, output logic [7:0] q [4]);  always_ff @(posedge clk) for(int i=0;i<4;i++)  q[i]<= (i==0) ? d : q[i-1]^d; endmodule
