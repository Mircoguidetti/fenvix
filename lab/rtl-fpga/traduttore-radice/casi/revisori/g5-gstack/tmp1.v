module t(input clk, input [7:0] x, output reg [7:0] y);
reg [7:0] tmp; integer i;
always @(posedge clk) begin tmp = 0; for (i=0;i<8;i=i+1) tmp[i] = x[7-i]; y <= y + tmp; end
endmodule
