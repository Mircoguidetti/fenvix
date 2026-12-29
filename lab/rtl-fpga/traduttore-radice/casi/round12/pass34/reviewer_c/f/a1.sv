module t(input clk, input [3:0] d, output reg [3:0] q);
reg [3:0] r; reg en=0;
always @(posedge clk) r = d;
always @(posedge clk) en <= !en;
always @* if (en) q = r;
endmodule
