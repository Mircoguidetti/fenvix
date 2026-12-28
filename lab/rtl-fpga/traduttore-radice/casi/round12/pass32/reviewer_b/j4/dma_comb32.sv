module dma_comb32(input clk, input [31:0] adr, lim, input [31:0] len, output err); assign err = adr+len > lim; endmodule
