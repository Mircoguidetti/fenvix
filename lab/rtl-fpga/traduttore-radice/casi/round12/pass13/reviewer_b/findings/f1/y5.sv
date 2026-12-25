module y5(input clk, input [7:0] b, input [3:0] n, output logic [7:0] q); initial q <= 4; always @(posedge clk) for (int i=0;i<8;i++) if (i<n) q[i] <= b[i]; else break; endmodule
