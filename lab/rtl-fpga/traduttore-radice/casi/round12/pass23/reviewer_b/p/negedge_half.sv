module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [3:0] d; logic [7:0] q; always_ff @(negedge clk) d<=a[3:0]; always_ff @(posedge clk) q<={a[3:0],d}; assign y=q; logic [3:0] e; logic [7:0] p; always_ff @(negedge clk) e<=a[3:0]; always @(posedge clk) p<={a[3:0],e}; assign r=p;

endmodule
