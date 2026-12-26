module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic l; always_latch if(~clk) l<=a[0]|rst; wire g=l&clk; logic [7:0] q,p; always_ff @(posedge g or posedge rst) if (rst) q<=0; else q<=q+b; always_ff @(posedge clk or posedge rst) if(rst) p<=0; else if (a[0]) p<=p+b; assign y=q; assign r=p;

endmodule
