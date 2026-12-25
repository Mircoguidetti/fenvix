module a4(input clk, input [1:0] a, input [3:0] d, output logic [7:0] q); always_ff @(posedge clk) q[{a,2'b0} +: 4] <= d; endmodule
