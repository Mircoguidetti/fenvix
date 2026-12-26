module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt35(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0,l1; wire e0,e1;
 always_ff @(posedge clk) q <= q ^ s0;
 wire [9:0] s0; assign s0[9 +: 1] = e1; assign s0[5 +: 4] = l1; assign s0[1 +: 4] = l0; assign s0[0 +: 1] = e0;
 always @* if (e0) l0 = d[3:0];
 always_latch if (s0[9]) l1 <= (q[3:0] | s0[1 +: 4]);
 assign e1 = (!clk) & (s0[1 +: 4] != 0);
 assign e0 = !clk;
 assign z = 0;
 assign y = {s0};
endmodule
