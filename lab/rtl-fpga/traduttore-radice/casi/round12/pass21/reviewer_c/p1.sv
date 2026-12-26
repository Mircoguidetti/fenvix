interface bus(input clk); logic v; logic [1:0] s; endinterface
module pa(input clk, input [3:0] x, output logic [1:0] o, output logic [1:0] r);
 bus a(clk); bus b(clk); always_ff @(posedge clk) begin a.v <= x[0]; b.v <= x[1]; end
 always_ff @(posedge clk) begin o[0] <= $past(a.v); o[1] <= $past(b.v); r[0] <= $rose(a.v); r[1] <= $rose(b.v); end
endmodule
module leaf(input clk, input d, output logic q); always_ff @(posedge clk) q <= d; endmodule
module pb(input clk, input [3:0] x, output logic [1:0] o, output logic [1:0] r);
 leaf a(clk, x[0], ), b(clk, x[1], );
 always_ff @(posedge clk) begin o[0] <= $past(a.q); o[1] <= $past(b.q); r[0] <= $rose(a.q); r[1] <= $rose(b.q); end
endmodule
module cons(bus a, bus b, output logic [1:0] o, output logic [1:0] r);
 always_ff @(posedge a.clk) begin o[0] <= $past(a.v); o[1] <= $past(b.v); r[0] <= $rose(a.v); r[1] <= $rose(b.v); end
endmodule
module pc(input clk, input [3:0] x, output logic [1:0] o, output logic [1:0] r);
 bus a(clk); bus b(clk); always_ff @(posedge clk) begin a.v <= x[0]; b.v <= x[1]; end
 cons k(a, b, o, r);
endmodule
module pd(input clk, input [3:0] x, output logic [1:0] o, output logic [1:0] r);
 typedef struct packed {logic a; logic b;} t; t s; always_ff @(posedge clk) s <= x[1:0];
 always_ff @(posedge clk) begin o[0] <= $past(s.a); o[1] <= $past(s.b); r[0] <= $rose(s.a); r[1] <= $rose(s.b); end
endmodule
module pe(input clk, input [3:0] x, output logic [1:0] o, output logic [1:0] r);
 for (genvar i = 0; i < 2; i++) begin : g leaf u(clk, x[i], ); always_ff @(posedge clk) begin o[i] <= $past(u.q); r[i] <= $rose(u.q); end end
endmodule
module pf(input clk, input [3:0] x, output logic [1:0] o, output logic [1:0] r);
 bus b[2](clk);
 for (genvar i = 0; i < 2; i++) begin : g always_ff @(posedge clk) b[i].v <= x[i]; always_ff @(posedge clk) begin o[i] <= $past(b[i].v); r[i] <= $rose(b[i].v); end end
endmodule
