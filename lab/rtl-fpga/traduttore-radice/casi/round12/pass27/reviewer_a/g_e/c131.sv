//C c0=6,c1=4,c2=4
module c131(input c0, c1, c2, input e, f, input [1:0] d, output logic [3:0] o0, o1, output o2);
wire unused = 0;
logic l0; always_latch if (d[0] | c2) l0 = c0;
wire w0 = !l0 & !c1;
always_ff @(negedge l0) o0 <= o0 + 1;
always_ff @(negedge l0 or posedge w0) if (!e) o1 <= ~o1;
assign o2 = 0;
endmodule
