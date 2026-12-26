module m1(input clk, input ck, input en, input [3:0] a, output logic [3:0] o);
logic l; always_latch if (ck) l = en;
always_ff @(posedge l) o <= o + 1;
endmodule
module m2(input clk, input ck, input en, input [3:0] a, output logic [3:0] o, q);
logic l; always_latch if (ck) l = en;
always_ff @(posedge clk or posedge l) if (l) o <= 0; else o <= o + 1;
always_ff @(posedge clk) q <= a;
endmodule
module m3(input clk, input ck, input en, input [3:0] a, output logic [3:0] o, q);
logic l; always_latch if (ck) l = en;
wire g = clk & l;
always_ff @(posedge g) o <= o + 1;
always_ff @(negedge clk) q <= a;
endmodule
module m4(input clk, input ck, input en, input [3:0] a, output logic [3:0] o, q);
logic [3:0] m [0:1]; always_latch if (ck) m[en] = a;
always_ff @(posedge clk iff m[0][1]) o <= o + 1;
always_ff @(posedge m[1][0]) q <= a;
endmodule
module m5(input clk, input ck, input en, input [3:0] a, output logic [3:0] o, q);
logic t; always_ff @(posedge ck) t <= ~t;
logic u; always_ff @(posedge clk) u <= t;
always_ff @(posedge clk iff (u ^ t)) o <= o + 1;
always_ff @(posedge ck iff (u ^ t ^ clk)) q <= q + a;
endmodule
module m6(input clk, input ck, input en, input [3:0] a, output logic [3:0] o, q);
function logic f(input logic x); return x & ck; endfunction
always_ff @(posedge clk iff f(en)) o <= o + 1;
always_ff @(posedge clk) if (f(a[0])) q <= q + a;
endmodule
module m7(input clk, input ck, input en, input [3:0] a, output logic [3:0] o, q);
always_ff @(posedge clk) o <= {o[2:0], $past(ck)};
always_ff @(posedge clk) q <= {q[2:0], $rose(ck)};
endmodule
module m8(input clk, input ck, input en, input [3:0] a, output logic [3:0] o, q);
logic r; always_ff @(posedge clk or negedge r) if (!r) o <= 0; else o <= o + 1;
always_latch if (!ck) r = en | a[0];
always_ff @(edge ck) q <= q + o;
endmodule
