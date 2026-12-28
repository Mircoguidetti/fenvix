module g4(input clk, input [7:0] d, output logic [3:0][7:0] q);  always_ff @(posedge clk) for(int i=0;i<4;i++)  q[i]<= (i==0) ? d : q[i-1]^d; endmodule
