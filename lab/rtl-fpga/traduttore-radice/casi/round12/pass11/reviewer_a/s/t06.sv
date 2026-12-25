module t06(input clk, input signed [31:0] a, input signed [31:0] b, input st, output logic signed [31:0] q [4]);
 for (genvar g = 0; g < 4; g++) begin : l always_ff @(posedge clk) if (st) q[g] <= a / (g == 0 ? -1 : g == 1 ? b : g); end
endmodule
