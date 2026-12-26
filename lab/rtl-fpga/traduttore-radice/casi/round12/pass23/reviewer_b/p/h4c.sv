module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
localparam logic [1:0] N=3; always_comb begin y=0; repeat(N+2'd1) y=y+a; end assign r=0;

endmodule
