//# c
module t(input clk, input [7:0] a, output [7:0] o); reg [7:0] m [255:0]; reg [7:0] ad; integer k; initial for (k=0;k<256;k=k+1) m[k] = k ^ (k >> 3); always @(posedge clk) begin ad <= a; if (a[7]) m[a ^ 8'h40] <= ad; end assign o = m[ad]; endmodule
