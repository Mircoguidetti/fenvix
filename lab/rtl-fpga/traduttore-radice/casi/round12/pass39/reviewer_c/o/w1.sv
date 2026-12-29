module w1(input clk, input [2:0] i, input x, output logic [3:0] g); always_ff @(posedge clk) begin g<='0; g[int'(i)]<=x; end endmodule
