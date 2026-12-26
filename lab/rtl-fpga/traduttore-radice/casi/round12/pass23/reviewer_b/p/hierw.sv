module leaf(input clk); logic [7:0] q; always_ff @(posedge clk) q<=q+1; endmodule
module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
leaf l(clk); always_ff @(posedge clk) y<=l.q; logic [7:0] c; always_ff @(posedge clk) begin c<=c+1; r<=c; end

endmodule
