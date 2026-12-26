module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [3:-4] v; logic [7:0] q; logic signed [2:0] k; assign v=a; assign k=3'(i); assign y={v[-1:-4],v[3:0],v[-2],v[k],v[-3+:3]}; assign r={a[3:0],a[7:4],a[2],a[3'(k+4)],a[3:1]};

endmodule
