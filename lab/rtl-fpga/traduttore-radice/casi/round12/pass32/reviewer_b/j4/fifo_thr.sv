module fifo_thr(input clk, input [31:0] base, ptr, input [7:0] idx, output reg last); always_ff @(posedge clk) last <= ptr < base + {idx,2'b00}; endmodule
