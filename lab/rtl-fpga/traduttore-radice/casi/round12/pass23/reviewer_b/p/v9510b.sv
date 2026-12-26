module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
wire [63:0] s={i,56'd0,a[4:0]}; logic signed [31:0] W; assign W=w; logic [7:0] t; assign t=W>>>s; logic [3:0] u; assign u=(W>>>s)>>4; assign y={u,t}; logic [31:0] z; assign z=i!=0?{32{w[31]}}:32'(W>>>a[4:0]); assign r={z[7:4],z[7:0]};

endmodule
