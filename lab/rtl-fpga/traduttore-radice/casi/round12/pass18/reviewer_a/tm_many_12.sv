module t(input clk, input [11:0] a, output reg [7:0] y); reg [11:0] ok = '1; always @(posedge clk) ok <= a;
 wire f0 = ^(ok + 12'd0) | (ok[0] & ~a[0]);
 wire f1 = ^(ok + 12'd1) | (ok[1] & ~a[1]);
 wire f2 = ^(ok + 12'd2) | (ok[2] & ~a[2]);
 wire f3 = ^(ok + 12'd3) | (ok[3] & ~a[3]);
 wire f4 = ^(ok + 12'd4) | (ok[4] & ~a[4]);
 wire f5 = ^(ok + 12'd5) | (ok[5] & ~a[5]);
 wire f6 = ^(ok + 12'd6) | (ok[6] & ~a[6]);
 wire f7 = ^(ok + 12'd7) | (ok[7] & ~a[7]);
 wire f8 = ^(ok + 12'd8) | (ok[8] & ~a[8]);
 wire f9 = ^(ok + 12'd9) | (ok[9] & ~a[9]);
 wire f10 = ^(ok + 12'd10) | (ok[10] & ~a[10]);
 wire f11 = ^(ok + 12'd11) | (ok[11] & ~a[11]);
 wire r = ~f0 & ~f1 & ~f2 & ~f3 & ~f4 & ~f5 & ~f6 & ~f7 & ~f8 & ~f9 & ~f10 & ~f11; always @(posedge clk or negedge r) if (!r) y <= 0; else y <= y + 1; endmodule
