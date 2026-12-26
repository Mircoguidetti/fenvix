module pass #(parameter W=1)(input [W-1:0] i, output [W-1:0] o); assign o = i; endmodule
module lt287(input clk, input a, input g, input [7:0] d, output logic [7:0] q, output logic [3:0] z, output [31:0] y);
 logic [3:0] l0; wire e0;
 logic [3:0] s0; always_comb s0 = {l0};
 always_ff @(posedge clk) q <= q ^ s0 ^ s0;
 assign e0 = a;
 assign z = 0;
 wire [4:0] s1 = {e0,l0};
 always @* if (s1[4]) l0 = d[3:0];
 assign y = {s0,s1};
endmodule
