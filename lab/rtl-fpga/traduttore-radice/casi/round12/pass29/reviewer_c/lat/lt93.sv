module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt93(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [1:0] l0,l1; wire e0,e1;
 assign e1 = !clk & a;
 wire [3:0] s0 = {e0,e1,l1};
 always_latch if (e0) l0 <= d[1:0];
 assign e0 = a;
 always @* if (s0[2]) l1 = (d[1:0] ^ l0);
 assign z = 0;
 always_ff @(posedge clk) q <= q ^ {l0,l1,e0,e1};
 assign y = {s0};
endmodule
