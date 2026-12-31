module fa(input a, b, ci, output s, co); assign {co, s} = a + b + ci; endmodule
module sx #(parameter W = 8) (input signed [W-1:0] a, input [W-1:0] b, output signed [W:0] y, output [3:0] n); assign y = a + $signed(b), n = {a[W-1], b[W-1], a > $signed(b), a[0]}; endmodule
module i01(input clk, input [3:0] a, b, input ci, input signed [3:0] p, input [11:0] q, output [3:0] s, output co, output signed [11:0] y, output [5:0] n, output reg [7:0] r, t, output [6:0] bus, output [1:0] u2);
 wire [3:0] c; fa f[3:0](.a(a), .b(b), .ci({c[2:0], ci}), .s(s), .co(c)); assign co = c[3];
 sx u(.a(p), .b(q), .y(y), .n(n[3:0])); sx #(.W(3)) v(.a(p - 4'sd1), .b(p[1:0]), .y({n[5:4], u2}), .n());
 tri [6:0] z; assign z = a[0] ? q[6:0] : 7'bz; assign z = (!a[0] & a[1]) ? {3'b0, b} : 7'bz; assign z = a[1:0] == 0 ? 7'h55 : 'z; assign bus = z;
 always @(posedge clk) begin r <= 8'hff; r[a[2:0]] <= 0; r[3:2] <= b[1:0]; if (ci) r <= {r[0], r[7:1]}; {t[7:4], t[3:0]} <= {t[3:0], u.n}; end
endmodule
