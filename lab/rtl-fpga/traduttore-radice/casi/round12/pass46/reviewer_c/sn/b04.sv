module b04(input clk, input [2:0] a, input d, output logic [4:0] q); always_ff @(posedge clk) q[a] <= d; endmodule
