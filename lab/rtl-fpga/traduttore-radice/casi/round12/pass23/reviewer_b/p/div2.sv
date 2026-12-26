module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic d; logic [7:0] q,p; initial d=0; always_ff @(posedge clk) d<=~d; always_ff @(posedge d) q<=q+1; always_ff @(posedge clk) if(!d) p<=p+1;
assign y=q; assign r=p;

endmodule
