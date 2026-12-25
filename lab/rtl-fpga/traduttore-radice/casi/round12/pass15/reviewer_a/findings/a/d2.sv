module t(input clk, input [7:0] d, output reg [7:0] q); reg r; reg late; wire p = r & ~late; always @(posedge clk) r <= #1 ~r; initial r=0;
always @(r) late <= #2 r; always_latch if (p) q = d; endmodule
