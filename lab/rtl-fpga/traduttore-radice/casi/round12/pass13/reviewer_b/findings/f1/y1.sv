module y1(input clk, input [99:0] b, output logic [99:0] q); initial q <= 4; always @(posedge clk) for (int i=0;i<100;i++) q[i] <= b[i]; endmodule
