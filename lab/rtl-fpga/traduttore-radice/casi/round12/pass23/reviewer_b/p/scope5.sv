module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] v; assign v=a; always_comb begin automatic logic [7:0] q=v; begin automatic logic [7:0] v=q+1; r=0; y=v; end end always_comb y[0]=0;

endmodule
