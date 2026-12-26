module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] v; assign v=a; always_comb begin int s; s=v; begin s=s+v; begin int v; v=1; s=s+v; end end y=s; end assign r=a+a+1;

endmodule
