module t(input clk, input [31:0] a, mask, output logic hit); always_ff @(posedge clk) hit <= (a & mask) == (32'h40001000 & mask) && mask > 32'hffff0000; endmodule
