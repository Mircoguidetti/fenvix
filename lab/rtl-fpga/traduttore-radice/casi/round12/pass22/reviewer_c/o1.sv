interface bus; logic [7:0] d; logic v; function automatic logic hot(); return v & d[0]; endfunction function automatic logic [7:0] add(input [7:0] x); return x + d; endfunction modport m(input d,v, import hot, import add); endinterface
module c1(bus.m a, bus.m b, output logic y); always @* y = a.v & b.hot(); endmodule
module t1(input clk, input [7:0] x, input [7:0] z, output y); bus p(), q(); assign p.d=x; assign p.v=x[1]; assign q.d=z; assign q.v=z[1]; c1 u(p,q,y); endmodule
module t2(input clk, input [7:0] x, input [7:0] z, output [7:0] y); bus p[2](); for (genvar i=0;i<2;i++) begin assign p[i].d=x+i; assign p[i].v=z[i]; end assign y = p[0].d ^ p[1].add(z); endmodule
module sub(input clk, input [7:0] x, output logic [7:0] q); logic [7:0] st; always_ff @(posedge clk) st<=x; function automatic [7:0] get(input [7:0] k); return st^k; endfunction assign q=st; endmodule
module t3(input clk, input [7:0] x, input [7:0] z, output logic [7:0] y); wire [7:0] a,b; sub s0(clk,x,a), s1(clk,z,b); always @* y = s0.st + s1.get(x); endmodule
module t4(input clk, input [7:0] x, input [7:0] z, output logic [7:0] y); wire [7:0] a,b; sub s0(clk,x,a), s1(clk,z,b); always @* y = s1.st + s1.get(x); endmodule
module t5(input clk, input [7:0] x, input [7:0] z, output logic [7:0] y); logic [7:0] g; always_ff @(posedge clk) g<=z; function [7:0] f1(input [7:0] k); f1=k+g; endfunction function [7:0] f2(input [7:0] k); f2=f1(k); endfunction always @(x or g) y=f2(x); endmodule
module t6(input clk, input [7:0] x, input [7:0] z, output logic [7:0] y); logic [7:0] g; always_ff @(posedge clk) g<=z; function [7:0] f1(input [7:0] k); f1=k+g; endfunction always @(x) y=f1(x); endmodule
module t7(input clk, input [7:0] x, input [7:0] z, output logic [7:0] y); always @(x) y=x+z; endmodule
module t8(input clk, input [7:0] x, input [7:0] z, output logic [7:0] y); logic [7:0] g; always_ff @(posedge clk) g<=z; task k(output [7:0] o); o=g+x; endtask always @* k(y); endmodule
module t9(input clk, input [7:0] x, input [7:0] z, output wire [7:0] y); logic [7:0] g; always_ff @(posedge clk) g<=z; function [7:0] f1(input [7:0] k); f1=k+g; endfunction sub s(clk, f1(x), y); endmodule
module t10(input clk, input [7:0] x, input [7:0] z, output logic [7:0] y); logic [7:0] g; always_ff @(posedge clk) g<=z; function [7:0] f1(input [7:0] k); f1=k+g; endfunction wire [7:0] w = f1(x); assign y=w; endmodule
module t11(input clk, input [7:0] x, input [7:0] z, output logic [7:0] y); logic [7:0] g [2]; always_ff @(posedge clk) begin g[0]<=z; g[1]<=x; end always @(g[0]) y=g[0]+g[1]; endmodule
module t12(input clk, input [7:0] x, input [7:0] z, output logic [7:0] y); logic [7:0] g; always_ff @(posedge clk) g<=z; generate if (1) begin: q function [7:0] f1(input [7:0] k); f1=k+g; endfunction end endgenerate assign y=q.f1(x); endmodule
module t13(input clk, input [7:0] x, input [7:0] z, output logic [7:0] y); logic [7:0] g; always_ff @(posedge clk) g<=z; for (genvar i=0;i<8;i++) assign y[i] = f1(x[i]); function f1(input k); f1=k^g[3]; endfunction endmodule
