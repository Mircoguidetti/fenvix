module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] v; assign v=a; always_comb begin logic [7:0] q; q=v; y=q; begin logic [3:0] z; z=v; begin logic [7:0] v; v=b; y=y+v+z; end end end assign r=a+b+a[3:0];

endmodule
