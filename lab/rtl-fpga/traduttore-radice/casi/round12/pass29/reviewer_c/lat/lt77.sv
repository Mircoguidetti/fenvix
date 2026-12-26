module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt77(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1; wire e0,e1;
 always @* if (e0) l0 = (q[1:0] ^ s0[2]);
 always_ff @(negedge clk) q <= q ^ {l0,l1,e0,e1};
 logic [3:0] s0; always_comb s0 = {e1,e0,l0};
 assign e0 = a;
 always_latch if (s0[3]) l1 <= (d[1:0] & s0[0 +: 2]);
 assign e1 = (a) & (s0[0 +: 2] != 0);
 always_ff @(posedge e0) z <= z + 1;
 assign y = {s0};
endmodule
