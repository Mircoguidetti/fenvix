// two clocks, = across domains, coincident edges, generated clocks through hierarchy
module a1(input clk, ck, input [7:0] a, output logic [7:0] o, q);
logic [7:0] x; always @(posedge clk) x = a; always @(posedge ck) o <= x; always @(negedge ck) q <= x + o;
endmodule
module a2(input clk, ck, input [7:0] a, output logic [7:0] o, q);
logic d; always_ff @(posedge clk) d <= ~d; logic [7:0] x; always_ff @(posedge clk) x <= a; always_ff @(posedge d) o <= x; always_ff @(posedge ck) q <= o;
endmodule
module a3(input clk, ck, input [7:0] a, output logic [7:0] o, q);
wire c1 = clk ^ ck; always_ff @(posedge c1) o <= o + a; wire c2 = clk | ck; always_ff @(negedge c2) q <= q ^ o;
endmodule
module a4(input clk, ck, input [7:0] a, output logic [7:0] o, q);
logic [7:0] m [0:3]; logic [1:0] w, r; always_ff @(posedge clk) begin m[w] <= a; w <= w + 1; end always_ff @(posedge ck) begin r <= r + 1; o <= m[r]; m[r] <= 0; end assign q = m[w];
endmodule
module a5(input clk, ck, input [7:0] a, output logic [7:0] o, q);
logic r; always_ff @(posedge ck) r <= a[0]; always_ff @(posedge clk or negedge r) if (!r) o <= q; else o <= o + 1; always_ff @(posedge ck or posedge o[2]) if (o[2]) q <= a; else q <= q + 1;
endmodule
module a6(input clk, ck, input [7:0] a, output logic [7:0] o, q);
logic s, t; always_ff @(posedge clk or posedge t) if (t) s <= 0; else s <= a[0]; always_ff @(posedge ck or negedge s) if (!s) t <= 0; else t <= 1; assign o = {s, t}; always @(s or t) q = q + 1;
endmodule
module a7(input clk, ck, input [7:0] a, output logic [7:0] o, q);
logic [7:0] l; always_latch if (clk) l = a; always_ff @(posedge ck) o <= l; always_latch if (!ck) q = l + o;
endmodule
module a8(input clk, ck, input [7:0] a, output logic [7:0] o, q);
logic e1, e2; always_latch if (!clk) e1 = a[0]; always_latch if (!ck) e2 = a[1] & e1; wire g1 = clk & e1, g2 = ck & e2, g3 = g1 | g2; always_ff @(posedge g3) o <= o + 1; always_ff @(posedge g1 or posedge g2) q <= q + 1;
endmodule
