module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lat(input e, d, output logic q); always_latch if (e) q = d; endmodule
module lu122(input clk, input clk2, input a, input g, input [2:0] d, output logic [3:0] q, output logic r2, output [31:0] y);
 wire [2:0] s6; assign s6[0] = e0; assign s6[1] = q[0]; assign s6[2] = l4;
 struct packed {logic f0; logic f1; logic f2;} s5; assign s5 = {q[0], s3[0], r2};
 always_ff @(negedge clk) q <= {q[2:0] ^ d[2:0], q[0] ^ s3[0]};
 wire [2:0] s3; assign s3[0] = l1; assign s3[1] = l2; assign s3[2] = q[0];
 logic l2; always @* if (d[1] & l1) l2 = r2 ^ e0;
 always_ff @(posedge l4) r2 <= d[0] ^ r2;
 wire e0 = q[0];
 logic l1; always @* if (!clk2) l1 = ~q[1];
 logic l0; always @* if (e0) l0 = q[1] & d[0];
 logic l4; always_latch if (e0 & s3[1]) l4 = q[0] & l1;
 assign y = {s3, s5, s6, l0, l1, l2, l4};
endmodule
