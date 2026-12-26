//# b
module t(input clk, input [7:0] a, output reg [7:0] o); reg [7:0] r; integer i; always @(posedge clk) begin: x for (i=0;i<8;i=i+1) begin if (a[i]) disable x; r[i] = ~r[i]; end r = r + 1; end initial r = 0; always @* o = r ^ i[7:0]; endmodule
