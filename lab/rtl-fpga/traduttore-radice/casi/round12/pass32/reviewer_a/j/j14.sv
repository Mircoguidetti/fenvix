// j14 timer 64
module t(input clk, input [31:0] wd, input we, output reg irq); reg [63:0] mtime, cmp; always_ff @(posedge clk) begin mtime <= mtime + 1; if (we) cmp <= {cmp[31:0], wd}; irq <= mtime >= cmp; end endmodule
