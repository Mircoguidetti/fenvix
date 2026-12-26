package tp; task dec(input [1:0] k, input [3:0] v, output [3:0] y); case (k) 0: y = v; 1: y = ~v; endcase endtask endpackage
interface ti; task dec(input [1:0] k, input [3:0] v, output [3:0] y); case (k) 0: y = v; 1: y = ~v; endcase endtask endinterface
module ta(input clk, input [1:0] k, input [3:0] v, output logic [3:0] o); always @(posedge clk) tp::dec(k, v, o); endmodule
module tb(input clk, input [1:0] k, input [3:0] v, output logic [3:0] o); ti i(); always @(posedge clk) i.dec(k, v, o); endmodule
module automatic tc(input clk, input [1:0] k, input [3:0] v, output logic [3:0] o);
 task static dec(input [1:0] k, input [3:0] v, output [3:0] y); case (k) 0: y = v; 1: y = ~v; endcase endtask always @(posedge clk) dec(k, v, o); endmodule
module td(input clk, input [1:0] k, input [3:0] v, output logic [3:0] o);
 task dec(input [1:0] k, input [3:0] v, output [3:0] y); begin : b if (k[1]) disable b; y = v; end endtask always @(posedge clk) dec(k, v, o); endmodule
module te(input clk, input [1:0] k, input [3:0] v, output logic [3:0] o);
 task sub(input e, input [3:0] v, inout [3:0] y); if (e) y = v; endtask
 task dec(input [1:0] k, input [3:0] v, output [3:0] y); sub(k[1], v, y); endtask always @(posedge clk) dec(k, v, o); endmodule
module tf(input clk, input [1:0] k, input [3:0] v, output logic [3:0] o);
 task dec(input [1:0] k, input [3:0] v, output [3:0] y); for (int i = 0; i < 4; i++) begin if (i == k) break; y[i] = v[i]; end endtask always @(posedge clk) dec(k, v, o); endmodule
module tg(input clk, input [1:0] k, input [3:0] v, output logic [3:0] o);
 task dec(input [1:0] k, input [3:0] v, output [3:0] y); for (int i = 0; i < 4; i++) begin if (i == k) continue; y[i] = v[i]; end endtask always @(posedge clk) dec(k, v, o); endmodule
module th(input clk, input [1:0] k, input [3:0] v, output logic [3:0] o);
 task dec(input [1:0] k, input [3:0] v, output [3:0] y); for (int i = 0; i < k; i++) y[i] = v[i]; endtask always @(posedge clk) dec(k, v, o); endmodule
module ti_(input clk, input [1:0] k, input [3:0] v, output logic [3:0] o);
 task dec(input [1:0] k, input [3:0] v, output [3:0] y); for (int i = 0; i < 4; i++) if (i != k) y[i] = v[i]; endtask always @(posedge clk) dec(k, v, o); endmodule
module tj(input clk, input [1:0] k, input [3:0] v, output logic [3:0] o);
 task dec(input [1:0] k, input [3:0] v, output [3:0] y); for (int i = 0; i < 4; i++) y[i | k] = v[i]; endtask always @(posedge clk) dec(k, v, o); endmodule
module tk(input clk, input [1:0] k, input [3:0] v, output logic [15:0] o);
 task lane(input [1:0] k, input [3:0] v, output [15:0] y); for (int b = 0; b < 4; b++) y[{k, 2'b00} + b] = v[b]; endtask always @(posedge clk) lane(k, v, o); endmodule
module tl(input clk, input [1:0] k, input [3:0] v, output logic [15:0] o);
 task lane(input [1:0] k, input [3:0] v, output [3:0][3:0] y); for (int b = 0; b < 4; b++) y[k][b] = v[b]; endtask always @(posedge clk) lane(k, v, o); endmodule
module tm(input clk, input [1:0] k, input [3:0] v, output logic [15:0] o);
 task lane(input [1:0] k, input [3:0] v, output [15:0] y); for (int b = 0; b < 4; b++) y[k*4 + b +: 1] = v[b]; endtask always @(posedge clk) lane(k, v, o); endmodule
