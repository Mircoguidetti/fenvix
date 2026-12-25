//--- starinit
module t(input clk, input go, output logic busy, output logic [1:0] st);
 logic [1:0] state = 0; logic idle = 0; always @(posedge clk) if (go) state <= state + 1;
 always @* idle = state == 0; assign busy = ~idle; assign st = state;
endmodule
//--- starinit2
module t(input clk, input go, output logic [3:0] n);
 logic [3:0] cnt = 4'd3, nxt = 4'd9; always @(posedge clk) if (go) cnt <= nxt;
 always @* nxt = cnt + 1; assign n = nxt;
endmodule
//--- stream
module t(input [11:0] a, output logic [11:0] o, p, output logic [15:0] q); assign o = {<<8{a}}; assign p = {<<5{a}}; assign q = {<<8{a}}; endmodule
//--- tri1
module t(input a, output y, z); tri1 w; tri0 v; assign y = w; assign z = v; endmodule
//--- tri1p
module s(input tri1 en, input a, output y); assign y = en & a; endmodule
module t(input a, output y); s u(.en(), .a(a), .y(y)); endmodule
//--- psgn
module t(input [3:0] a, output y, z); parameter signed P = 8'hff; localparam signed [3:0] Q = 4'hf; assign y = P < 0; assign z = Q < $signed(a); endmodule
//--- instarr
module s(input [1:0] a, input c, output [1:0] y); assign y = c ? a : ~a; endmodule
module t(input [7:0] a, input [3:0] c, output [7:0] y, z); s u[3:0](.a(a), .c(c), .y(y)); s v[0:3](.a(a), .c(c[0]), .y(z)); endmodule
//--- pow
module t(input signed [3:0] s, input signed [2:0] n, input [2:0] u, output logic signed [15:0] o, output logic [15:0] p, q); assign o = s ** n; assign p = u ** n; assign q = s ** u; endmodule
//--- shr
module t(input signed [7:0] a, input [7:0] u, output logic [7:0] y, z, w); assign y = (a >>> 1) + u; assign z = (a >>> 1) + 8'sd0; assign w = u[0] ? a >>> 1 : u; endmodule
//--- gates
module t(input [2:0] a, output [5:0] y); nand (y[0], a[0], a[1], a[2]); buf (y[1], y[2], a[0]); not #1 (y[3], a[1]); xnor (y[4], a[0], a[1], a[2]); bufif1 (y[5], a[0], a[1]); endmodule
//--- loopvar
module t(input [7:0] a, output logic [3:0] y); integer i; always @* begin y = 0; for (i = 0; i < 8; i = i + 1) if (a[i]) y = i; end endmodule
//--- modret
module t(input [7:0] a, output logic [7:0] y); function [7:0] f(input [7:0] x); begin f = x; f[0] = 1; if (x[1]) f = f + 1; end endfunction assign y = f(a); endmodule
//--- usport
module s(input signed [7:0] a, output signed [7:0] y); assign y = a >>> 1; endmodule
module t(input [7:0] a, input signed [3:0] b, output [15:0] y, z); s u(a, y); s v(b, z); endmodule
//--- cntones
module t(input [6:0] a, output logic [3:0] y, output logic o, p, output logic [31:0] c); assign y = $countones(a); assign o = $onehot(a); assign p = $onehot0(a); assign c = $clog2(a); endmodule
//--- implicit
module t(input [3:0] a, b, output y); assign w = a + b; assign y = w; endmodule
//--- concatl
module t(input [3:0] a, b, output logic [3:0] s, output logic c, output logic [4:0] d); assign {c, s} = a + b; assign d = {a + b}; endmodule
//--- undef
module t(input clk, input [1:0] a, output logic [3:0] y); logic [3:0] m [3] = '{1, 2, 3}; assign y = m[a]; endmodule
//--- defaultlogic
module t(input clk, input a, output logic y); always_ff @(posedge clk) y <= #1 a; endmodule
