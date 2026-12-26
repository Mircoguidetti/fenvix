module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
typedef struct packed {logic c; logic [2:0] z;} s; s k; assign k={clk,3'd0}; logic [7:0] q,p; always_ff @(posedge k.c) q<=q+a; always_ff @(posedge clk) p<=p+a; assign y=q; assign r=p;

endmodule
