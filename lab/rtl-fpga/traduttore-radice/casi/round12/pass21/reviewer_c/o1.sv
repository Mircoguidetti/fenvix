module oa(input clk, input [7:0] x, input [1:0] k, output logic [7:0] o);
 task t(input [7:0] v, output [7:0] y); for (int i = 0; i < 8; i += 2) y[i] = v[i]; endtask
 always @(posedge clk) begin logic [7:0] z; t(x, z); o <= z; end
endmodule
module ob(input clk, input [7:0] x, input [1:0] k, output logic [7:0] o);
 task put(input [1:0] at, input [3:0] v, output [3:0] y); for (int i = 0; i < 2; i++) y[at + i] = v[i]; endtask
 always @(posedge clk) begin put(k, x[3:0], o[3:0]); o[7:4] <= 0; end
endmodule
module oc(input clk, input [7:0] x, input [1:0] k, output logic [7:0] o);
 task put(input [0:0] at, input [3:0] v, output [7:0] y); for (int i = 0; i < 4; i++) y[at*4 + i] = v[i]; endtask
 always @(posedge clk) put(k[0], x[3:0], o);
endmodule
module od(input clk, input [7:0] x, input [1:0] k, output logic [7:0] o);
 task put(input [0:0] at, input [3:0] v, output [7:0] y); y[at*4 +: 4] = v; endtask
 always @(posedge clk) put(k[0], x[3:0], o);
endmodule
module oe(input clk, input [7:0] x, input [1:0] k, output logic [7:0] o);
 typedef struct {logic [3:0] a; logic [3:0] b;} s_t; s_t s;
 task dec(input [1:0] k, input [7:0] v, output s_t y); case (k) 0: y.a = v[3:0]; 1: y.b = v[3:0]; endcase endtask
 always @(posedge clk) dec(k, x, s);
 assign o = {s.a, s.b};
endmodule
module of_(input clk, input [7:0] x, input [1:0] k, output logic [7:0] o);
 typedef struct packed {logic [3:0] a; logic [3:0] b;} s_t;
 task dec(input [1:0] k, input [7:0] v, output s_t y); case (k) 0: y.a = v[3:0]; 1: y.b = v[3:0]; endcase endtask
 always @(posedge clk) dec(k, x, o);
endmodule
module og(input clk, input [7:0] x, input [1:0] k, output logic [7:0] o);
 function [7:0] f(input [1:0] k, input [7:0] v, output [7:0] y); f = v; if (k[0]) y = v; endfunction
 logic [7:0] q; 
 always @(posedge clk) begin logic [7:0] z; q <= f(k, x, z); o <= z; end
endmodule
module oh(input clk, input [7:0] x, input [1:0] k, output logic [7:0] o);
 task t(input [7:0] v, output [7:0] y); int i; for (i = 0; i < 8; i = i + 2) y[i] = v[i]; endtask
 always @(posedge clk) begin t(x, o); end
endmodule
