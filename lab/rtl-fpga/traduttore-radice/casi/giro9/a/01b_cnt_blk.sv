// @ cnt_blk - clk=2
module cnt_blk(input clk, input [7:0] d, output reg [7:0] q, output reg tick);
integer cnt = 0;
always @(posedge clk) begin cnt = cnt + 1; if (cnt == 3) begin cnt = 0; tick = ~tick; end end
initial tick = 0;
reg [7:0] a; always @(posedge clk) a <= a + d;
always @(posedge tick) q <= a;
endmodule
