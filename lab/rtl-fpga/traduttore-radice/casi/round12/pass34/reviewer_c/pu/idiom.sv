module t(input clk, input [3:0] a, output reg [7:0] q);
reg p = 0;
always @(posedge clk) begin p <= 0; if (a[0]) p <= 1; end
always @(posedge p) q <= q + 1;
endmodule
