module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic signed [64:0] p,q; assign p={a[0],w,w}; assign q={b[0],w,~w}; assign y={p>q,p>=q,p<0,(p>>>1)<q,8'(p%7),8'(q/3)}; logic signed [79:0] P,Q; assign P=p; assign Q=q; assign r={P>Q,P>=Q,P<0,(P>>>1)<Q,8'(P%80'sd7),8'(Q/80'sd3)};

endmodule
