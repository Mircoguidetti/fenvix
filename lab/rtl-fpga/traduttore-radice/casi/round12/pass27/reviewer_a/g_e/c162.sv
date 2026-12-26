//C c0=10@3
module c162(input c0, input e, f, input [1:0] d, output logic [3:0] o0, o1, output o2);
wire unused = 0;
logic l0; always_ff @(negedge c0) l0 <= !e;
wire w0 = !l0 & !e;
logic l1; always_latch if (!l0) l1 = (!l0 & !w0);
wire w1 = l1 & !f;
logic [1:0] l2_; always_latch if (e) l2_ = {(c0 | l1), l0}; wire l2 = l2_[d[1]];
always_ff @(posedge l0 iff (!l2 & c0)) o0 <= o0 + {3{w1}};
always_ff @(posedge l1 iff (!f & !l0) or negedge l2) if (!c0) o1 <= d;
assign o2 = (!l2 & !l0);
endmodule
