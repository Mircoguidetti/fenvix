module t(input clk, input rst, input en, input [7:0] x, output [3:0] y);
reg [7:0] r;
always @(posedge clk) begin if (en) r[3:0] <= x[3:0]; if (x[0]) r[7:4] <= x[7:4]; end
assign y = r[3:0];
endmodule
