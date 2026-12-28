module dma_comb(input clk, input [31:0] adr, lim, input [15:0] len, output err); assign err = adr+len > lim; endmodule
