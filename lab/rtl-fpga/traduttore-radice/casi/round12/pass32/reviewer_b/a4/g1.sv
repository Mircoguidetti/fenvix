module g1(input clk, input [3:0] d, output logic [3:0] q);  genvar i; generate for(i=0;i<4;i++) begin: b always_ff @(posedge clk) q[i]<= (i==0) ? d[0] : q[i-1]^d[i]; end endgenerate endmodule
