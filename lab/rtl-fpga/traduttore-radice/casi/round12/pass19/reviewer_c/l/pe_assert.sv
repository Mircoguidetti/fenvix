module t(input clk, input [7:0] d, output reg [7:0] q);
wire [7:0] w = 8'ha5;
always @(posedge clk) begin q <= d; assert (w[11:4] == 8'h0a) else q <= 0; end
endmodule
