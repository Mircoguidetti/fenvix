interface bus; logic v; logic [1:0] s; endinterface
module sa(input clk, input [3:0] x, output [1:0] o);
 bus a(); bus b(); assign a.s = x[1:0]; assign b.s = x[3:2];
 assign o = a.s; assign o = b.s;
endmodule
module leaf(input [1:0] d, output [1:0] q); assign q = d; endmodule
module sb(input clk, input [3:0] x, output [1:0] o);
 leaf a(x[1:0], ), b(x[3:2], );
 assign o = a.q; assign o = b.q;
endmodule
module sc(input clk, input [3:0] x, output [1:0] o);
 function automatic [1:0] f(input [3:0] v); return v[1:0]; endfunction
 function automatic [1:0] g(input [3:0] v); return v[3:2]; endfunction
 assign o = f(x); assign o = g(x);
endmodule
module sd(input clk, input [3:0] x, output logic [3:0] o);
 bus a(); bus b(); assign a.v = x[0]; assign b.v = x[1];
 always @(posedge clk iff a.v or posedge clk iff b.v) o <= x;
endmodule
module se(input clk, input [3:0] x, output [1:0] o);
 assign o = x[1:0]; assign o = x[3:2];
endmodule
module sf(input clk, input [3:0] x, output logic [3:0] o);
 typedef struct packed {logic [1:0] a; logic [1:0] b;} t; t s; assign s = x; 
 wire [1:0] w; assign w = s.a; assign w = s.b; assign o = w;
endmodule
