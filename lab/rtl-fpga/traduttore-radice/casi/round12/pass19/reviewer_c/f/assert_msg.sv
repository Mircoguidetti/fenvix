module t(input clk, input c, v, output reg [3:0] q);
always_ff @(posedge clk) if (v) assert (c) $display("a;b"); else q <= q + 1;
endmodule
