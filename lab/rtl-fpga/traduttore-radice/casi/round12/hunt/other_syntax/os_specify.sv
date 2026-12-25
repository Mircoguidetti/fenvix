module os_specify(input clk, input a, output q); specify (a => q) = 1; endspecify assign q = ~a; endmodule
