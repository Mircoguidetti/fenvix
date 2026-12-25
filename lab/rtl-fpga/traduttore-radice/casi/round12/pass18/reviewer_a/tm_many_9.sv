module t(input clk, input [8:0] a, output reg [7:0] y); reg [8:0] ok = '1; always @(posedge clk) ok <= a;
 wire f0 = ^(ok + 9'd0) | (ok[0] & ~a[0]);
 wire f1 = ^(ok + 9'd1) | (ok[1] & ~a[1]);
 wire f2 = ^(ok + 9'd2) | (ok[2] & ~a[2]);
 wire f3 = ^(ok + 9'd3) | (ok[3] & ~a[3]);
 wire f4 = ^(ok + 9'd4) | (ok[4] & ~a[4]);
 wire f5 = ^(ok + 9'd5) | (ok[5] & ~a[5]);
 wire f6 = ^(ok + 9'd6) | (ok[6] & ~a[6]);
 wire f7 = ^(ok + 9'd7) | (ok[7] & ~a[7]);
 wire f8 = ^(ok + 9'd8) | (ok[8] & ~a[8]);
 wire r = ~f0 & ~f1 & ~f2 & ~f3 & ~f4 & ~f5 & ~f6 & ~f7 & ~f8; always @(posedge clk or negedge r) if (!r) y <= 0; else y <= y + 1; endmodule
