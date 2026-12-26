module ua(input clk, input [3:0] x, output logic [1:0] o);
 always_comb begin
  unique if (x[1:0] == 2'd1) o = 1; else if (x[2:0] == 3'd5) o = 2; else o = 0;
 end
endmodule
module ub(input clk, input [3:0] x, output logic [1:0] o);
 function automatic logic f(input [3:0] v); return v[0]; endfunction
 function automatic logic g(input [3:0] v); return v[1]; endfunction
 always_comb begin
  unique if (f(x)) o = 1; else if (!g(x)) o = 2; else o = 0;
 end
endmodule
interface bus; logic v; logic [1:0] s; endinterface
module arb(bus a, bus b, output logic [1:0] o);
 always_comb begin
  unique if (a.s == 2'd0) o = 1; else if (b.s == 2'd1) o = 2; else o = 0;
 end
endmodule
module uc(input clk, input [3:0] x, output logic [1:0] o);
 bus a(); bus b(); assign a.s = x[1:0]; assign b.s = x[3:2]; assign a.v=0; assign b.v=0;
 arb k(a, b, o);
endmodule
module ud(input clk, input [3:0] x, output logic [1:0] o);
 typedef struct {logic [1:0] a; logic [1:0] b;} t; t s;
 assign s.a = x[1:0]; assign s.b = x[3:2];
 always_comb begin
  unique if (s.a == 2'd0) o = 1; else if (s.b == 2'd1) o = 2; else o = 0;
 end
endmodule
module ue(input clk, input [3:0] x, output logic [1:0] o);
 always_comb begin
  unique if (x[1:0] == 2'd1) o = 1; else if (x[3:2] == 2'd2) o = 2; else o = 0;
 end
endmodule
module leaf(input [1:0] d, output [1:0] q); assign q = d; endmodule
module uf(input clk, input [3:0] x, output logic [1:0] o);
 leaf a(x[1:0], ), b(x[3:2], );
 always_comb begin
  unique if (a.q == 2'd1) o = 1; else if (b.q == 2'd2) o = 2; else o = 0;
 end
endmodule
module ug(input clk, input [3:0] x, output logic [1:0] o);
 always_comb begin
  unique if (~x[1:0]) o = 1; else if (x[1:0]) o = 2; else o = 0;
 end
endmodule
