module samp2(input clk, input [7:0] d, output reg [7:0] y, output reg [7:0] z, output reg s, output reg p);
 reg div=0; reg [7:0] cnt=0;
 always @(posedge clk) begin div<=~div; cnt<=cnt+d; end
 always @(posedge div) begin y <= $past(cnt); z <= $past(d,2); s <= $rose(cnt[0]); p<= $stable(cnt[1]); end
endmodule
