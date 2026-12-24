module samp4(input clk, input rst_n, input [7:0] d, output reg [7:0] y, output reg [7:0] z);
 reg [7:0] cnt; reg r;
 always @(posedge clk) begin cnt<=cnt+d; r <= d[0]; end
 always @(posedge clk or negedge r) if (!r) begin y <= $sampled(cnt); z<=cnt; end else begin y<=y+1; z<=z+1; end
endmodule
