// internal tristate bus with one-hot enables, bufif, supply, tri1
module drv(input oe, input [7:0] d, output tri [7:0] y); assign y = oe ? d : 8'hzz; endmodule
module t(input clk, input [1:0] s, input [7:0] a, b, c, output [7:0] y, output reg [7:0] q, output z1, input en);
  wire [7:0] bus; wire [3:0] sel = 4'b1 << s; drv u0(sel[0], a, bus), u1(sel[1], b, bus); assign bus = sel[2] ? c : 8'bz; assign bus = sel[3] ? q : 'z; assign y = bus; always @(posedge clk) q <= bus + 1;
  tri1 t1; bufif1 g(t1, a[0], en); assign z1 = t1;
endmodule
