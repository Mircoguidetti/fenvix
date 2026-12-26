`define CHECK(c) assert (c);
module t(input clk, input ok, en, output reg [3:0] n);
always @(posedge clk) if (en) `CHECK(ok) else n <= n + 1;
endmodule
