// t - clk=2
module t(input clk, input [127:0] x, input y, input [6:0] a, output reg [7:0] o, output reg [7:0] z);
reg [127:0] r9; reg [23:0] cnt;
always_ff @(posedge clk) begin case(a[1:0]) 0: r9<=x; 1: r9[120:3]<=((x[11:0]<<a)+$unsigned($signed(x[7:0])>>>a[1:0])); 2: r9[a]<=y; default: r9<=x[11:0]; endcase end
always_ff @(posedge clk) o<=r9[17:10]^r9[99:92];
always_ff @(posedge clk) begin cnt<=cnt+1; if (cnt==24'h123456) z<=r9[7:0]-x[7:0]; end
endmodule
