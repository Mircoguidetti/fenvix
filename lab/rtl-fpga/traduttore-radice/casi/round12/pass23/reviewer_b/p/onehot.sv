module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y={$onehot(a),$onehot0(a),$countones({a,b}),$isunknown(a),$bits(w),$size(a),$left(w),$right(w)}; assign r={$countones(a)==1,$countones(a)<2,32'($countones(a)+$countones(b)),1'b0,32'd32,32'd8,32'd31,32'd0};

endmodule
