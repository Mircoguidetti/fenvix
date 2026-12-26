//C c0=4,c1=6
module c116(input c0, c1, input e, f, input [1:0] d, output logic [3:0] o0, o1, output o2);
wire unused = 0;
logic l0; always_ff @(posedge c0) l0 <= c1;
wire w0 = !l0 & !l0;
logic l1 = 1; always_latch if (w0 & !f) l1 = (c0 & l0);
always_ff @(negedge l1) o0 <= o0 + {3{c1}};
always_ff @(posedge w0) o1 <= ~o1;
assign o2 = 0;
endmodule
