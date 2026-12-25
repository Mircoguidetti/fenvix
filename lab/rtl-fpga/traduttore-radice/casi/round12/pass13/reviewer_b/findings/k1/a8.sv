interface ai; logic [3:0] d; logic en; modport m(output d, output en); modport s(input d, input en); endinterface
module a8m(ai.m p, input [3:0] a); assign p.d = a; assign p.en = 1'b1; endmodule
module a8(input clk, input [3:0] a, output logic [3:0] q, r); ai b[2](); a8m m0(b[0], a); a8m m1(b[1], ~a); always_ff @(posedge clk) begin if (b[0].en) q <= b[0].d; if (b[1].en) r <= b[1].d; end endmodule
