package p; typedef enum logic [2:0] {A, B, C, D} st_t; typedef struct packed {logic [3:0] x; st_t s;} t; endpackage
interface bus(input clk); logic [7:0] d; logic v, r; modport m(output d, v, input r); modport s(input d, v, output r); property ph; @(posedge clk) v && !r |=> v; endproperty chk: assert property (ph) else $display("no %m"); endinterface
module src(bus.m b, input [7:0] a, input e); assign b.d = a; assign b.v = e; endmodule
module h3(input clk, input [7:0] a, input e, r, output p::st_t st, output logic [7:0] q, output [6:0] o);
 import p::*; bus b1(clk), b2(clk); src s1(b1, a, e), s2(b2, ~a, r); assign b1.r = r, b2.r = e; t x;
 always_ff @(posedge clk) begin unique case (st) A: if (e) st <= B; B: st <= C; C: st <= r ? D : A; D: st <= A; endcase if (b1.v && b1.r) q <= b1.d ^ b2.d; x <= '{x: a[3:0], s: st}; if (q == 3) $display("%d %p", st, x); end
 assign o = x;
 final $display("end %0d", q);
endmodule
