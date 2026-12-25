module x3(input clk, input [7:0] b, output logic [7:0] q); initial q <= 4; always @(posedge clk) for (int i=0;i<8;i++) if (b[0]) q[i] <= b[i]; endmodule
