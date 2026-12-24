module t(input clk, input [7:0] a, b, input s, output wire [7:0] y, output wire [3:0] z, output logic q);
 tri [7:0] bus; assign bus = s ? a : 8'hzz; assign bus = !s ? b : 8'bz; assign y = bus;
 wand [3:0] w; assign w = a[3:0]; assign w = b[3:0]; wor [3:0] o; assign o = a[7:4]; assign o = b[7:4]; assign z = w ^ o;
 tri1 p; assign p = s ? 1'bz : a[0]; bufif1 (n, a[1], s); pulldown (n); wire n;
 always_ff @(posedge clk) q <= p ^ n;
endmodule
