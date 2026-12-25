module sr #(parameter W=8)(input clk, input d, output logic [W-1:0] q); always_ff @(posedge clk) for (int i=0;i<W;i++) q[i] <= i==0 ? d : q[i-1]; endmodule
module t_d7(input clk, input a, b, output y, output logic q); wire w; assign w = a; assign w = b; assign y = w; always_ff @(posedge clk) q <= w; endmodule
