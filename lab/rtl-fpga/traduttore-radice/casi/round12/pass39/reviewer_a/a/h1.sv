module h1(input logic clk, input logic [7:0] a, output logic [7:0] y); wire [7:0] w; assign w[3:0]=a[3:0]; assign w[7:4]=a[7:4]; logic [7:0] c=0; always @(w) c = c + 1; assign y=c; endmodule
module h2(input logic clk, input logic [7:0] a, output logic [7:0] y); wire [7:0] w; assign w=~(~a); logic [7:0] c=0; always @(w) c = c + 1; assign y=c; endmodule
module h3(input logic clk, input logic [7:0] a, b, output logic [7:0] y); logic [7:0] w; always_comb begin w = b; if (a[0]) w = a; else w = a; end logic [7:0] c=0; always @(w) c = c + 1; assign y=c; endmodule
module h4(input logic clk, input logic a, b, output logic [7:0] y); wire w; assign w = b ? a : a; logic [7:0] c=0; always @(negedge w) c = c + 1; assign y=c; endmodule
module h5(input logic clk, input logic a, b, output logic [7:0] y); wire w; assign w = (a & b) | (a & ~b); logic [7:0] c=0; always @(negedge w) c = c + 1; assign y=c; endmodule
module h6(input logic clk, input logic a, b, output logic [7:0] y); logic w [0:1]; assign w[0]=a; assign w[1]=b; logic [7:0] c=0; always @(negedge w[0]) c = c + 1; assign y=c; endmodule
module h7(input logic clk, input logic a, b, output logic [7:0] y); logic [1:0] w; assign w={b,a}; logic [7:0] c=0; always @(negedge w[0]) c = c + 1; assign y=c; endmodule
module s8(input logic a, output logic [7:0] y); /*verilator no_inline_module*/ logic [7:0] c=0; always @(negedge a) c = c + 1; assign y=c; endmodule
module h8(input logic clk, input logic a, b, output logic [15:0] y); s8 u(.a(a),.y(y[7:0])); s8 v(.a(b),.y(y[15:8])); endmodule
module h9(input logic clk, input logic [7:0] a, output logic [7:0] y); logic [7:0] w; always_comb for(int i=0;i<8;i++) w[i]=a[i]; logic [7:0] c=0; always @(w) c = c + 1; assign y=c; endmodule
module h10(input logic clk, input logic [7:0] a, output logic [7:0] y); function automatic [7:0] f(input [7:0] x); logic [7:0] t; t=x; return t; endfunction logic [7:0] w; assign w=f(a); logic [7:0] c=0; always @(w) c = c + 1; assign y=c; endmodule
module h11(input logic clk, input logic [99:0] a, output logic [7:0] y); logic [99:0] w; assign w=a; logic [7:0] c=0; always @(w) c = c + 1; assign y=c; endmodule
module h12(input logic clk, input logic a, b, output logic [7:0] y); wire w /*verilator public*/; assign w = a; logic [7:0] c=0; always @(negedge w) c = c + 1; assign y=c; endmodule
module h13(input logic clk, input logic a, b, output logic [7:0] y); wire w; assign w = clk; logic [7:0] c=0; always @(negedge w) c = c + 1; assign y=c; endmodule
module h14(input logic clk, input logic a, b, output logic [7:0] y); typedef struct packed {logic p; logic q;} t; t w; assign w.p = a; assign w.q=b; logic [7:0] c=0; always @(negedge w.p) c = c + 1; assign y=c; endmodule
