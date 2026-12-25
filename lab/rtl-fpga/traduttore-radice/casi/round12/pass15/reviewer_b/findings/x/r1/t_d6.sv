module sr #(parameter W=8)(input clk, input d, output logic [W-1:0] q); always_ff @(posedge clk) for (int i=0;i<W;i++) q[i] <= i==0 ? d : q[i-1]; endmodule
module t_d6(input clk, input [7:0] a, output logic [7:0] y); wire [7:0] n1, n2; assign #1 n1 = ~a; always @(posedge clk) y <= #1 n1; endmodule
