module y3(input clk, c2, input [99:0] b, output logic [100:0] q); always @(posedge c2) q[100] <= b[3]; always @(posedge clk) for (int i=0;i<100;i++) q[i] <= b[i]; endmodule
