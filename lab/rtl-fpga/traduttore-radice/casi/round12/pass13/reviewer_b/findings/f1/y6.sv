module y6(input clk, input rst, input [7:0] b, output logic [7:0] q); logic [7:0] q2; always @(negedge clk) q[7] <= b[7]; always @(posedge clk) for (int i=0;i<7;i++) q[i] <= b[i]; endmodule
