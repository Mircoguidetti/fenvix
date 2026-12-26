module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] q; always_ff @(posedge clk) begin q<=a; y<=$past(a)+$past(a,2); end logic [7:0] p1,p2; always_ff @(posedge clk) begin p1<=a;p2<=p1; r<=p1+p2; end

endmodule
