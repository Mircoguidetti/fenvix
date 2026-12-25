module in9(input clk, input [7:0] d, output reg [7:0] q);
 reg rst_n; initial begin rst_n = 1; rst_n <= 0; end always @(posedge clk) rst_n <= 1;
 always @(posedge clk or negedge rst_n) if (!rst_n) q <= 5; else q <= q + d;
endmodule
