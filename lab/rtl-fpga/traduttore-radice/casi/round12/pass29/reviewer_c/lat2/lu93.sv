module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lat(input e, d, output logic q); always_latch if (e) q = d; endmodule
module lu93(input clk, input clk2, input a, input g, input [2:0] d, output logic [3:0] q, output logic r2, output [31:0] y);
 always_ff @(posedge l5) r2 <= l3 ^ r2;
 wire e4 = !clk;
 wire l4; lat u4(.e(e4), .d(~q[1]), .q(l4));
 wire e3 = d[0];
 wire l5; lat u5(.e(e5), .d(a), .q(l5));
 wire e5 = s1[0] & l3;
 logic l2; always_latch if (s1[2]) l2 = l0 ^ s1[2];
 logic l0; always @* if (!clk) l0 = q[0] ^ q[1];
 always_ff @(posedge clk2) q <= {q[2:0] ^ d[2:0], s1[1] ^ g};
 wire l3; lat u3(.e(e3), .d(a), .q(l3));
 wire [3:0] s1 = {q[1], q[1], q[0], r2};
 struct packed {logic f0; logic f1; logic f2;} s6; assign s6 = {l3, d[2], l2};
 assign y = {s1, s6, l0, l2, l3, l4, l5};
endmodule
