module t(input clk, input [3:0] a, b, input [1:0] s, input en, output logic [3:0] y, z, output logic [7:0] w);
// tristate bus inside, pull, two drivers with strengths
wire [3:0] bus; assign bus = en ? a : 4'bz; assign bus = !en ? b : 4'bz; 
wire [3:0] bb; bufif1 g0(bb[0], a[0], s[0]); bufif0 g1(bb[0], b[0], s[0]); assign bb[3:1] = s[1] ? a[3:1] : 'z; pulldown p(bb[1]); pullup q(bb[2]); pulldown r3(bb[3]);
always_ff @(posedge clk) begin y <= bus; z <= bb; end
tri1 [7:0] t1; assign t1 = en ? {a, b} : 8'hzz; assign w = t1;
endmodule
