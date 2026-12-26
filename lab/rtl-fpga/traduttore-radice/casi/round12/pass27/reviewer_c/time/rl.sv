module top(input clk, input [8:0] s, output logic [31:0] y); logic [31:0] t [512]; initial for (int i=0;i<512;i++) t[i] = i*7919; always_ff @(posedge clk) y <= t[s]; endmodule
