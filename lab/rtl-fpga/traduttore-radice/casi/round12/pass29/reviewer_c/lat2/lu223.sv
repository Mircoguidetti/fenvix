module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lat(input e, d, output logic q); always_latch if (e) q = d; endmodule
module lu223(input clk, input clk2, input a, input g, input [2:0] d, output logic [3:0] q, output logic r2, output [31:0] y);
 wire e5 = !clk;
 always_ff @(posedge e3) r2 <= l5 ^ r2;
 wire e1 = clk2 & q[0];
 logic l1; always @* if (e1) l1 = q[1] ^ e1;
 logic l5; always_latch if (e5) l5 = ~s2.f0;
 logic l4; always @* if (e4) l4 = ~e3;
 logic l3; always @* if (e3) l3 = e1 ^ d[2];
 always_ff @(posedge clk) q <= {q[2:0] ^ d[2:0], l6 ^ l6};
 wire e3 = !clk;
 struct packed {logic f0; logic f1;} s2; assign s2 = {e1, r2};
 wire e6 = clk2 & l1;
 logic l0; always @* if (!clk | q[0]) l0 = ~q[1];
 logic l6; always_latch if (e6) l6 = e4;
 wire e4 = clk2 & a;
 assign y = {s2, l0, l1, l3, l4, l5, l6};
endmodule
