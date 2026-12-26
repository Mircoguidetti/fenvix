module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lat(input e, d, output logic q); always_latch if (e) q = d; endmodule
module lu269(input clk, input clk2, input a, input g, input [2:0] d, output logic [3:0] q, output logic r2, output [31:0] y);
 wire [2:0] s2 = {q[1], l0, e0};
 wire e0 = !clk | d[2];
 wire l0; lat u0(.e(e0), .d(r2 & q[0]), .q(l0));
 wire [2:0] s1 = {e0, r2, l0};
 wire e3 = !clk | e0;
 always_ff @(posedge clk2) q <= {q[2:0] ^ d[2:0], s2[2] ^ s1[2]};
 always_ff @(posedge q[1]) r2 <= e3 ^ r2;
 logic l3; always_latch if (e3) l3 = q[1] & e3;
 assign y = {s1, s2, l0, l3};
endmodule
