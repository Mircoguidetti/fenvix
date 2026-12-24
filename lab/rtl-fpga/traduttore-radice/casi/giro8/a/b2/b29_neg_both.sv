module b29_neg_both(input clk, input rst_n, input [3:0] d, output reg [3:0] q, output reg [3:0] r);
always @(negedge clk or negedge rst_n) if (!rst_n) q <= 1; else q <= d; always @(posedge clk) r <= q;
endmodule
