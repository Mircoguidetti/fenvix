module b24_async_low_inv(input clk, input rst, input [3:0] d, output reg [3:0] q);
wire rn = ~rst; always @(posedge clk or negedge rn) if (!rn) q <= 4'h7; else q <= q + d;
endmodule
