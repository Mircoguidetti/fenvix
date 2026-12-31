// open when the clock is high: what enters is seen
module icg (input ck, e, output g); reg l; always @(ck or e) if (ck) l <= e; assign g = ck & l; endmodule
module l3 (input clk, rst_n, go, done, input [7:0] d, output reg [7:0] y, output reg run);
  wire g; icg u (.ck(clk), .e(run), .g(g));
  always @(posedge clk or negedge rst_n) if (!rst_n) run <= 0; else begin if (go) run <= 1; if (done) run <= 0; end
  always @(posedge g) y <= y + d;
endmodule
