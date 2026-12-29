module t(input clk, input [3:0] a, b, output reg [7:0] q);
wire [7:0] z;
reg t=0; always @(posedge clk) begin t = t + 1; t = t + a[0]; end
always @(negedge t) q <= q + b;
endmodule
