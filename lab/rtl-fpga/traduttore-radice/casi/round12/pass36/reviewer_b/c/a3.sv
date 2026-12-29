module a3(input clk, input rst, input wv, output wr, input [11:0] wd, output rv, input rr, output [11:0] rd, output reg [3:0] cnt, input [7:0] sh, input signed [7:0] sg, output signed [15:0] dv, output signed [7:0] md);
 reg [11:0] m [0:7]; reg [2:0] wp, rp; reg full;
 assign wr = !full; assign rv = full || wp != rp; assign rd = m[rp];
 wire push = wv & wr, pop = rv & rr;
 always_ff @(posedge clk) if (rst) begin wp<=0; rp<=0; full<=0; cnt<=0; end else begin
  if (push) begin m[wp] <= wd; wp <= wp+1'b1; end
  if (pop) rp <= rp+1'b1;
  if (push && !pop && wp+3'd1==rp) full <= 1; else if (pop && !push) full <= 0;
  cnt <= cnt + push - pop; end
 assign dv = $signed({sh,sh}) / sg; assign md = $signed(sh) % sg;
endmodule
