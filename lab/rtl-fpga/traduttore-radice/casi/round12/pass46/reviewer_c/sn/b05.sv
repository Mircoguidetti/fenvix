module b05(input clk, input [2:0] a, input [1:0] d, output logic [7:0] q); always_ff @(posedge clk) q[a +: 2] <= d; endmodule
