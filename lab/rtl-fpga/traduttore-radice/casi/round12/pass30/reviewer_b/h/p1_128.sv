// t - clk=2
module t(input clk, input [127:0] x, input y, input [6:0] a, output reg [7:0] o);
reg [127:0] r9;
always_ff @(posedge clk) begin r9<=x; for(int i=0;i<5;i++) r9[i]<=x[i]^y; end
always_ff @(posedge clk) o<=r9[17:10]+r9[99:92];
endmodule
