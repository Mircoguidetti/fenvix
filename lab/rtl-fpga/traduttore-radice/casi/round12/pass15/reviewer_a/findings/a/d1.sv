module t(input clk, input [7:0] d, output reg [7:0] q); reg rst_n; initial begin rst_n <= 0; rst_n <= #10 1; end
always @(posedge clk) if (!rst_n) q <= 8'haa; else q <= d; endmodule
