module t(input clk, input [31:0] d, output logic [31:0] y); integer i; always @(posedge clk) for (i=7;i<32;i=i+8) y[i -: 8] <= d[i -: 8]; endmodule
