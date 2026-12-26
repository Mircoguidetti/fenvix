module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] q,p; always_ff @(posedge clk iff a[0]) q<=b; always_ff @(posedge clk) if(a[0]) p<=b; assign y=q; assign r=p;

endmodule
