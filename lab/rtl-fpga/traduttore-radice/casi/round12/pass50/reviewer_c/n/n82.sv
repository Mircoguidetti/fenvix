module n82s (input logic [1:0][7:0] i, output logic [1:0][7:0] o); always_comb begin o = i; o[0] = i[1]; end endmodule
module n82 #(parameter N = 3) (input logic clk, input logic [15:0] d, output logic [15:0] y); logic [N:0][15:0] c; assign c[0] = d; for (genvar g = 0; g < N; g++) n82s a (c[g], c[g+1]); always_ff @(posedge clk) y <= c[N]; endmodule
