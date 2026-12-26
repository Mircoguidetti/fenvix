//N
// round12/pass26/reviewer_c/rn9.sv rn9
module case_1627005002(input ck_m, input clk, en, input [7:0] a, output logic [7:0] q, r, output logic h); wire [7:0] k0 = 0; wire w = |((8'd3/k0)+8'd1); assign h = 0; logic l; always_latch if (en) l = w ? a[2] : ~a[0]; always_ff @(posedge ck_m iff l) begin q <= a; r <= r + q; end endmodule

