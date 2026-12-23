module t(input clk, input rst, input en, input [7:0] x, output [7:0] y);
reg [7:0] r;
always @(posedge clk) if (rst) r[1:0] <= 0;
always @(posedge clk) if (en) r[7:2] <= x[7:2];
assign y = r;
endmodule
