module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [7:0] q; logic rn; assign rn=~rst; always_ff @(posedge clk, negedge rn) if (!rn) q<=8'h5; else q<=q+a; assign y=q; logic [7:0] p; always_ff @(posedge clk, posedge rst) if (rst) p<=5; else p<=p+a; assign r=p;

endmodule
