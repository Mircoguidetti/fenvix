module d15_mix_assign_ff(input clk, input [3:0] a, input [3:0] b, output logic [7:0] q); assign q[3:0] = a ^ b; always_ff @(posedge clk) q[7:4] <= q[3:0];
endmodule
