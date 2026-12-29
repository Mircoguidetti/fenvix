module v6(input clk, input [1:0] p, input [2:0] i, input x, output logic [3:0] g); always_ff @(posedge clk) begin g<='0; g[int'(p)]<=x; end endmodule
