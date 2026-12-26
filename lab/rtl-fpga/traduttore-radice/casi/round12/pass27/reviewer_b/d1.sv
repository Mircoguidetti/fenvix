module dr(input [7:0] x, output [7:0] y); assign y = x; endmodule
module d1(input [7:0] a, b, output [7:0] o); wire [7:0] w; dr u1(a, w); dr u2(b, w); assign o = w; endmodule
module d2(input [7:0] a, b, output [7:0] o); wire [7:0] w; dr u1(a, w); assign w = b; assign o = w; endmodule
module d3(input [7:0] a, b, output [7:0] o); wire [7:0] w; assign w[5:0] = a; assign w[7:4] = b; assign o = w; endmodule
module d4(input [7:0] a, b, output [7:0] o); wire [7:0] w; assign w = a; assign w[3:0] = b; assign o = w; endmodule
module d5(input [7:0] a, b, output [7:0] o); wire [7:0] w; for (genvar g = 0; g < 2; g++) assign w = g ? a : b; assign o = w; endmodule
module d6(input [7:0] a, b, output [7:0] o); wire [7:0] w; assign {w, o} = {a, b}; assign w = b; assign o[0] = w[0]; endmodule
module d7(input [7:0] a, b, output [7:0] o); wire [7:0] w; buf (w[0], a[0]); buf(w[0], b[0]); assign w[7:1] = 0; assign o = w; endmodule
module d8(input [7:0] a, b, output [7:0] o); wire [7:0] w = a; dr u(b, w); assign o = w; endmodule
module sink(inout [7:0] x, input [7:0] d); assign x = d; endmodule
module d9(input [7:0] a, b, output [7:0] o); wire [7:0] w; sink u(w, a); sink v(w, b); assign o = w; endmodule
package hp; logic [7:0] g; function automatic logic [7:0] f(input logic [7:0] x); return x + g; endfunction endpackage
interface hi; logic [7:0] g; function automatic logic [7:0] f(input logic [7:0] x); return x + g; endfunction endinterface
module hm(input [7:0] g); function automatic logic [7:0] f(input logic [7:0] x); return x + g; endfunction function automatic logic [7:0] f2(input logic [7:0] x); return f(x); endfunction endmodule
module h1(input [7:0] a, b, output logic [7:0] o); always_comb hp::g = b; always @* o = hp::f(a); endmodule
module h2(input [7:0] a, b, output logic [7:0] o); hi u(); assign u.g = b; always @* o = u.f(a); endmodule
module h3(input [7:0] a, b, output logic [7:0] o); hm u(b); always @* o = u.f(a); endmodule
module h4(input [7:0] a, b, output logic [7:0] o); hm u(b); always @* o = u.f2(a); endmodule
module h5(input [7:0] a, b, output logic [7:0] o); if (1) begin : g function automatic logic [7:0] f(input logic [7:0] x); return x + b; endfunction end always @* begin case (a[0]) 0: o = 1; default: o = g.f(a); endcase end endmodule
module h6(input [7:0] a, b, output logic [7:0] o); logic [7:0] t; task st(input [7:0] x); t = x ^ b; endtask always @* begin st(a); o = t; end endmodule
module h7(input [7:0] a, b, output logic [7:0] o); let l(x) = x + b; always @* o = l(a); endmodule
module h8(input [7:0] a, b, output logic [7:0] o); function automatic logic [7:0] f(input logic [7:0] x, input logic [7:0] y = b); return x + y; endfunction always @* o = f(a); endmodule
module h9(input [7:0] a, b, output logic [7:0] o); virtual class K; endclass function automatic logic [7:0] f(input logic [7:0] x); return x + $unsigned(h9.b); endfunction always @(*) if (a[0]) o = f(a); else o = f(1); endmodule
