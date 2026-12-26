module oc(input clk, input [7:0] x, input [1:0] k, output reg [7:0] o);
 integer n;
 task put(input at, input [3:0] v, output [7:0] y); integer i; for (i = 0; i < 4; i = i + 1) y[at*4 + i] = v[i]; endtask
 always @(posedge clk) put(k[0], x[3:0], o);
endmodule
module oa(input clk, input [7:0] x, input [1:0] k, output reg [7:0] o);
 task t(input [7:0] v, output [7:0] y); integer i; for (i = 0; i < 8; i = i + 2) y[i] = v[i]; endtask
 always @(posedge clk) t(x, o);
endmodule
module od(input clk, input [7:0] x, input [1:0] k, output reg [7:0] o);
 task put(input at, input [3:0] v, output [7:0] y); y[at*4 +: 4] = v; endtask
 always @(posedge clk) put(k[0], x[3:0], o);
endmodule
module of_(input clk, input [7:0] x, input [1:0] k, output reg [7:0] o);
 reg [3:0] n;
 task cp(input [1:0] k, input [7:0] v, output [7:0] y); integer i; begin i = 0; while (i < 8) begin if (i < 8) y[i] = v[i]; i = i + 4; end end endtask
 always @(posedge clk) cp(k, x, o);
endmodule
