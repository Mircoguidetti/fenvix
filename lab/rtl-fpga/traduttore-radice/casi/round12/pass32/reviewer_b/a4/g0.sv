module g0(input clk, input [7:0] d, output logic [3:0][7:0] q);  genvar i; generate for(i=0;i<4;i++) begin: b always_ff @(posedge clk) q[i]<= i==0 ? d : q[i-1]+d; end endgenerate endmodule
