module icg (input ck, e, output g); reg l; always @(ck or e) if (!ck) l <= e; assign g = ck & l; endmodule
module n07 (input clk, rst_n, go, done, wp, input [7:0] d, output reg [7:0] y, output reg [1:0] run, output reg c);
  wire g; icg u (.ck(clk), .e(run[c] | done), .g(g));
  always @(posedge clk or negedge rst_n) if (!rst_n) begin run <= 0; c <= 0; end else begin if (go) run[wp] <= 1; if (done) begin run[c] <= 0; c <= ~c; end end
  always @(posedge g or negedge rst_n) if (!rst_n) y <= 0; else y <= y + d;
endmodule
