module t(input clk, input rst, input [7:0] a, b, input [2:0] i, j, input signed [7:0] sa, sb, input [31:0] w, output logic [63:0] y, r);
assign y={a>>-1, a<<(i-4), 8'(sa>>>(j-7))}; logic [31:0] s1,s2; assign s1=i-4; assign s2=j-7; assign r={8'd0,s1>7?8'd0:8'(a<<s1),s2>7?{8{sa[7]}}:8'(sa>>>s2)};

endmodule
