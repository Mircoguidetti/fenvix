module t(input clk, input [31:0] d, output logic [31:0] y); integer i; always @(posedge clk) for (i=0;i<4;i=i+1) y[i*8 +: 8] <= d[(3-i)*8 +: 8]; endmodule
