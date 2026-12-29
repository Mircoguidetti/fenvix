// -
module cell_ #(parameter int W = 4, parameter int E = 0, R = 0, B = 0, M = 0, G = 0, I = 0, parameter logic [W-1:0] V = 1)
 (input logic c, r, e, input logic [W-1:0] d, input logic [1:0] a, output logic [W-1:0] q, output logic f);
 logic k; logic [W-1:0] s; logic [W-1:0] n; logic lt;
 if (I) initial s = V;
 function automatic logic [W-1:0] nx(input logic [W-1:0] x, y); case (B) 0: return x + y; 1: return x ^ {y[0], y[W-1:1]}; 2: return x < y ? y - x : x; default: return y; endcase endfunction
 if (G == 0) assign k = c; else if (G == 1) begin always_latch if (!c) lt = e; assign k = c & lt; end else if (G == 2) assign k = ~c; else begin always_ff @(posedge c) lt <= e ^ lt; initial lt = 0; assign k = lt; end
 always_comb n = nx(s, d);
 if (M) begin : mm
   logic [W-1:0] m [0:3]; if (I) initial for (int i = 0; i < 4; i++) m[i] = W'(i) ^ V;
   if (M == 1) begin always_ff @(posedge k) if (e) m[a] <= d; assign s = m[a ^ 2'd1]; end
   else begin always_ff @(posedge k) begin s <= m[a]; if (e) m[a] <= d ^ s; end end
   end
 else if (R == 0) begin if (E == 0) always_ff @(posedge k) begin if (e) s <= n; end else if (E == 1) always_ff @(negedge k) s <= n; else always @(posedge k) begin s = n; if (e) s[0] = d[W-1]; end end
 else if (R == 1) begin always_ff @(posedge k or posedge r) if (r) s <= V; else if (e) s <= n; end
 else if (R == 2) begin always_ff @(posedge k or negedge r) if (!r) s <= '0; else s <= n; end
 else begin always_ff @(posedge k) if (r) s <= V; else s <= n; end
 assign q = s; assign f = s == V;
endmodule
module t(input clk, input ck2, input [2:0] x, input [32:0] d, output [164:0] q, output [4:0] f);
 logic [32:0] q0; logic f0; cell_ #(.W(33), .E(2), .R(0), .B(1), .M(0), .G(3), .I(1), .V(1)) u0(.c(ck2), .r(x[0]), .e(x[0]), .d(d + 1), .a(x[1:0]), .q(q0), .f(f0));
 logic [32:0] q1; logic f1; cell_ #(.W(33), .E(1), .R(0), .B(3), .M(2), .G(1), .I(0), .V(1)) u1(.c(ck2), .r(x[2]), .e(1'b1), .d(d), .a(x[1:0]), .q(q1), .f(f1));
 logic [32:0] q2; logic f2; cell_ #(.W(33), .E(1), .R(0), .B(1), .M(2), .G(0), .I(1), .V(0)) u2(.c(ck2), .r(f1), .e(x[1]), .d(q1 ^ d), .a(q1[1:0]), .q(q2), .f(f2));
 logic [32:0] q3; logic f3; cell_ #(.W(33), .E(0), .R(3), .B(2), .M(0), .G(2), .I(0), .V(1)) u3(.c(f2), .r(f1), .e(f0), .d(d + 1), .a(q0[1:0]), .q(q3), .f(f3));
 logic [32:0] q4; logic f4; cell_ #(.W(33), .E(2), .R(0), .B(3), .M(1), .G(3), .I(0), .V(2)) u4(.c(clk), .r(f3), .e(1'b1), .d(q1 + 1), .a(x[2:1]), .q(q4), .f(f4));
 assign q = {q0, q1, q2, q3, q4}; assign f = {f0, f1, f2, f3, f4};
endmodule
