module w2(input clk, input signed [2:0] i, input x, output logic [3:0] g); always_ff @(posedge clk) begin g<='0; g[int'(i)+1]<=x; end endmodule
