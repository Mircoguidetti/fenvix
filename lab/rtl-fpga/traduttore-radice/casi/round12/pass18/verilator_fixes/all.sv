module w1(input clk, input [7:0] a, output logic [8:0] p, output logic [7:0] ua1, ua2);
 assign p[8] = ^a[3:0]; always_comb begin p[7:0] = '0; if (p[8]) p[7:0] = 8'h3C; end
 logic [7:0] ua[1:3]; assign ua[3] = a; always_comb begin ua[1] = '0; ua[2] = ~ua[3]; if (ua[3][0]) ua[1] = 8'h5A; end assign ua1 = ua[1]; assign ua2 = ua[2];
endmodule
module w2(input clk, input [2:0] data, input en, input [7:0] c, output logic [2:0] result, output logic [8:0] q);
 logic [2:0] driven, resolved; always_comb begin for (int i = 0; i < 3; ++i) begin result[i] = resolved[i]; driven[i] = data[i]; end end assign resolved[2:1] = driven[2:1]; assign resolved[0] = driven[0];
 assign q[8] = ^c[7:4]; always_latch begin if (en) begin q[7:0] = '0; if (q[8]) q[7:0] = 8'hA5; end end
endmodule
module w3s #(parameter P = 1, parameter Q = 8, parameter S = 32'shffff_ffff)(output [15:0] b, output [39:0] s); assign b = $bits(P); assign s = 40'(S); endmodule
module w3(input clk, output [15:0] b0, b1, b2, b3, b4, output [39:0] s0, s1, s2, s3, s4);
 w3s #(.P(1'b1)) u0(b0, s0); w3s #(.P(1), .Q(5)) u1(b1, s1); w3s #(.P(1'b1), .Q(5)) u2(b2, s2); w3s #(.S(32'hffff_ffff)) u3(b3, s3); w3s #(.S(32'hffff_fffe)) u4(b4, s4);
endmodule
module w4(input clk, input [6:0] in, output logic a, output logic [1:0] b, output logic c, d);
 logic [6:0] vec; localparam bit [6:0] P = 7'h2a; always_ff @(posedge clk) begin vec <= in ^ 7'h55; a <= $past(vec[{1'b0, in[1:0]}]); b <= $past(vec[{1'b0, in[1:0]}+:2]); c <= $past(P[{1'b0, in[1:0]}]); d <= $stable(vec[in[1:0]]); end
endmodule
module w5(input clk, input [7:0] a, output [7:0] o, output [7:0] o2);
 function automatic integer f(input [31:0] i); int m[3] = '{default: 7}; return m[i]; endfunction
 localparam P0 = f(3); localparam P1 = f(2); assign o = a + P0; assign o2 = a + P1;
endmodule
module w6(input clk, input [4:0] a, output [2:0] o, output [1:0] p);
 // verilator lint_off SELRANGE
 assign o = a[0:2]; assign p = a[1:2];
endmodule
module w70 #(parameter V = 1)(output [7:0] o); assign o = V; endmodule
module w71 #(parameter V = 2)(output [7:0] o); w70 z(o); endmodule
module w7 #(parameter V = 4)(input clk, output [7:0] o, p); w71 m(o); defparam m.z.V = V; w70 z(p); defparam z.V = V + 100; endmodule
module w8(input clk, input a, b, input [3:0] d, output logic [3:0] q, r);
 always @(posedge clk iff a or posedge clk iff b) q <= q + d; always @(posedge clk iff a or negedge clk iff b) r <= r + d;
endmodule
module w9(input clk, input [31:0] a, input [40:0] s, output [31:0] o, p, output [63:0] q); assign o = a << 40'h1_0000_0001; assign p = a >> {s[1:0], 32'd1}; assign q = {32'b0, a} <<  {s[0], 32'd2}; endmodule
module w10(input clk, input [7:0] a, output logic [7:0] w, output logic [7:0] e); logic [2:0] q; always_ff @(posedge clk) begin for (int i = 0; i < 3; ++i) q[i] <= (i > 0) ? q[i-1] : a[0]; w <= {q, w[7:3]}; for (int i = 0; i < 4; i++) begin e[i] <= e[7-i]; e[7-i] <= e[i] ^ a[i]; end end endmodule
