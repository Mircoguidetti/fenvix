module z8(input [9:0] a, output [9:0] o, p, q);
 wire [2:0] k20; assign k20 = 3'h0; wire [3:0] k; assign k = 9;
 assign o = (({k20, a} < 18'bx1xx00xx) + a);
 assign p = (({k20, {2{a[3:0], k}}} >= 20'bx1xx00xx) + a);
 assign q = (13'({a, k20}) == 14'bx1xx00xx) + a;
endmodule
