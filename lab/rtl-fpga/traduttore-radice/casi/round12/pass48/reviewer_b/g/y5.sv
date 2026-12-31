// clock mux by a register, ripple counter as clocks, reset from another domain
module t(input ca, cb, rst_n, s, input [2:0] d, output reg [2:0] q, output [3:0] r, output reg [2:0] w, output reg z); reg sel; always @(posedge ca or negedge rst_n) if (!rst_n) sel<=0; else sel<=s; wire k = sel ? cb : ca; always @(posedge k) q <= d ^ {3{sel}};
 reg [3:0] rc; assign r = rc; always @(posedge ca or negedge rst_n) if (!rst_n) rc[0]<=0; else rc[0]<=~rc[0]; genvar i; generate for (i=1;i<4;i=i+1) always @(negedge rc[i-1] or negedge rst_n) if (!rst_n) rc[i]<=0; else rc[i]<=~rc[i]; endgenerate
 reg ra; always @(posedge cb) ra <= rst_n & r[1]; always @(posedge ca or negedge ra) if (!ra) w <= 0; else w <= w + q; always @(posedge rc[2]) z <= ^w; endmodule
//CLK=ca=2,cb=6@1
