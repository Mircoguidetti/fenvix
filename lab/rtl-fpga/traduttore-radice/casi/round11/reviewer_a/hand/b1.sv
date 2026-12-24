//// past1 clk=2,clk2=6@1
module past1(input clk, clk2, en, input [3:0] d, output reg [3:0] a, b, c, output reg e); reg [3:0] q; reg dv; always @(posedge clk) begin q <= q + d; dv <= ~dv; end
 always @(posedge clk) a <= $past(q, 3); always @(posedge clk2) b <= $past(q); always @(posedge dv) c <= $past(d ^ q, 2); always @(posedge clk2) e <= $rose(q[0]) ^ $fell(d); endmodule
//// past2
module past2(input clk, en, input [3:0] d, output reg [3:0] a, b, c); reg [3:0] q; always @(posedge clk) q <= q + d;
 always @(posedge clk) a <= $past(q, 2, en); always @(posedge clk) if (en) b <= $past(d); always @(posedge clk) c <= $past(q + d, 1, en, @(posedge clk)); endmodule
//// past_mem
module past_mem(input clk, we, input [1:0] a, r, input [3:0] d, output reg [3:0] q, p); reg [3:0] m [0:3]; always @(posedge clk) begin if (we) m[a] <= d; q <= $past(m[r]); p <= $sampled(m[r]); end endmodule
//// past_arr
module past_arr(input clk, rst, input [1:0] a, r, input [3:0] d, output reg [3:0] q, p); reg [3:0] m [0:3]; integer i; reg dv; always @(posedge clk) begin dv <= ~dv; if (rst) for (i=0;i<4;i=i+1) m[i] <= i; else m[a] <= d; end always @(posedge dv) begin q <= $past(m[r]); p <= $sampled(m[a]); end endmodule
//// past_fn
module past_fn(input clk, input [3:0] d, output reg [3:0] q); function [3:0] f(input [3:0] x); f = x + 1; endfunction always @(posedge clk) q <= f($past(d)) + $past(f(d)); endmodule
//// past_wire
module past_wire(input clk, sel, input [3:0] d, output reg [3:0] q, output [3:0] w); reg [3:0] c; reg dv; assign w = sel ? c : d; always @(posedge clk) begin c <= c+1; dv <= ~dv; end always @(posedge dv) q <= $past(w); endmodule
//// past_wire2
module past_wire2(input clk, input [3:0] d, output reg [3:0] q, r, output [3:0] w); reg [3:0] c; reg dv; assign w = c ^ 4'h9; always @(posedge clk) begin c <= c+d; dv <= ~dv; end always @(posedge dv) begin q <= $past(w); r <= $sampled(w) + w; end endmodule
//// past_neg
module past_neg(input clk, input [3:0] d, output reg [3:0] q, r); reg [3:0] c; always @(posedge clk) c <= c+d; always @(negedge clk) begin q <= $past(c); r <= $stable(c) ? r + 1 : d; end endmodule
//// past_blk
module past_blk(input clk, input [3:0] d, output reg [3:0] q, r); reg [3:0] c; always @(posedge clk) c = c+d; always @(posedge clk) begin q = $past(c); r = $sampled(c); end endmodule
//// past_gclk
module past_gclk(input clk, en, input [3:0] d, output reg [3:0] q, r); reg l; always_latch if (!clk) l = en; wire g = clk & l; reg [3:0] c; always @(posedge clk) c <= c + d; always @(posedge g) begin q <= $past(c); r <= $past(q) ^ $sampled(c); end endmodule
//// past_rst
module past_rst(input clk, rst_n, input [3:0] d, output reg [3:0] q, output reg f); reg r1, r2; always @(posedge clk or negedge rst_n) if (!rst_n) {r2,r1} <= 0; else {r2,r1} <= {r1,1'b1}; always @(posedge clk or negedge r2) if (!r2) begin q <= 0; f <= 0; end else begin q <= $past(d); f <= $rose(d[0]) | $changed(d[3:1]); end endmodule
//// idle1 clk=2,clk2=6@1
module idle1(input clk, clk2, input d, output reg q, output o); always @(posedge clk) q <= d; always @(posedge clk2) if (d) $display("x"); assign o = clk2; endmodule
//// idle2 clk=2
module idle2(input clk, input d, output o); always @(posedge clk) if (d) $display("x"); assign o = ~d; endmodule
//// idle3 clk=2
module idle3(input clk, input d, output o, output p); reg z = 1; always @(posedge clk) if (0) z <= d; assign o = ~d & z; assign p = clk; endmodule
//// idle4 clk=2,clk2=2
module idle4(input clk, clk2, input en, d, output reg q, output reg l); localparam ON=0; wire g = clk2 & en; always @(posedge g) if (ON) q <= d; always_latch if (clk) l = d; endmodule
//// idle5 a=2,b=4,c=6
module idle5(input a, b, c, input d, output reg q, r, output x); always @(posedge a) q <= d; always @(posedge b or posedge c) if (c) $write("r"); always @(posedge c) r <= r; assign x = q; endmodule
//// idle6 a=2,b=4
module idle6(input a, b, input d, input rst, output reg q, output reg [1:0] m); always @(posedge a) q <= d; always @(posedge b or posedge rst) if (rst) m <= 0; endmodule
//// digclk
module digclk(input \1clk , input d, output reg q); always @(posedge \1clk ) q <= d; endmodule
//// dollclk
module dollclk(input \$clk , input d, output reg q); always @(posedge \$clk ) q <= d; endmodule
//// dotport
module dotport(input clk, input [3:0] \a.b , \a_b , \a:b , output reg [3:0] \q.x , \q_x , \q[1] , \~q , \%z ); always @(posedge clk) begin \q.x <= \a.b ; \q_x <= \a_b ; \q[1] <= \a:b ; \~q <= \a.b + \a_b ; \%z <= ~\a:b ; end endmodule
//// junkport
module junkport(input clk, input [3:0] \junk~1 , view, \in , \out , reg_, input [4:0] i, output reg [3:0] o); always @(posedge clk) o <= \junk~1 ^ view ^ \in + \out - reg_[i +: 2]; endmodule
//// arrport
module arrport(input clk, input [3:0] a [0:1][1:0], input [1:0] i, output reg [3:0] o [2:0], output [3:0] \o_0_ ); always @(posedge clk) begin o[i] <= a[i[0]][i[1]]; end assign \o_0_ = o[0] + o[2]; endmodule
