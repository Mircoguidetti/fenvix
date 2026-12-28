module g2(input clk, input [3:0] d, output logic [3:0] q);  always_ff @(posedge clk) for(int i=0;i<4;i++)  q[i]<= (i==0) ? d[0] : q[i-1]^d[i]; endmodule
