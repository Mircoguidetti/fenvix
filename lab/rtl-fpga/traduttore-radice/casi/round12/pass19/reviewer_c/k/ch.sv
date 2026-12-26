module t(input clk, input [7:0] d, output reg [7:0] q);
`define CHK(c) assert (c);
reg [7:0] n;
always @(posedge clk) begin n <= n + 1; if (d[0]) `CHK(d != 8'hff) else q <= d; end
endmodule
