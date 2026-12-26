module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
int c1; always_ff @(posedge clk) begin static int k=5; k=k+1; y<=k; end
int k2=5; always_ff @(posedge clk) begin k2=k2+1; r<=k2; end

endmodule
