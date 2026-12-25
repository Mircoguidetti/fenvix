module rf_initial_loop(input clk, input [3:0] a, output [7:0] q); logic [7:0] t [0:15]; initial for (int i = 0; i < 16; i++) t[i] = 8'(i * i) ^ (i > 0 ? t[i - 1] : 8'h5); assign q = t[a]; endmodule
