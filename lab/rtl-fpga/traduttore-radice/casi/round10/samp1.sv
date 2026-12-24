module samp1(input clk, input [7:0] d, output reg [7:0] y, output reg [7:0] z, output reg s);
 reg div=0; reg [7:0] cnt=0;
 always @(posedge clk) begin div<=~div; cnt<=cnt+d; end
 always @(posedge div) begin y <= $sampled(cnt); z <= cnt; s <= $sampled(cnt)==cnt; end
endmodule
