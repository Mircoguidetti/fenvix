module d4(input clk, input [3:0] i, input [1:0] k, input d, output logic [7:0] m, output logic [7:0] n); always_ff @(posedge clk) begin m[i ^ 4'(k)] <= d; n[{i,1'b0}] <= d; end endmodule
