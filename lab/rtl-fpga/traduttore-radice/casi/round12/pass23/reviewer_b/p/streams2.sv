module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
logic [15:0] q; assign q={<<3{a,b}}; assign y=q; logic [15:0] x; assign x={a,b}; assign r={x[2:0],x[5:3],x[8:6],x[11:9],x[14:12],x[15]};

endmodule
