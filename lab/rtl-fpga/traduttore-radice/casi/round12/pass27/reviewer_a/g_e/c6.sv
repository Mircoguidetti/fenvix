//C c0=4,c1=10@3,c2=6@1
module c6(input c0, c1, c2, input e, f, input [1:0] d, output logic [3:0] o0, o1, output o2);
wire unused = 0;
logic l0; always_latch if (!f) l0 = c2;
wire w0 = l0 & c2;
logic [1:0] l1_; always_latch if (!c2) l1_ = {!c1, !c0}; wire l1 = l1_[d[1]];
wire w1 = !l1 | l0;
logic l2; always_ff @(posedge e) l2 <= (!c1 ? l0 : !c1);
always_ff @(negedge w1) o0 <= o0 + {3{!c1}};
always_ff @(posedge l1) o1 <= d;
assign o2 = 0;
endmodule
