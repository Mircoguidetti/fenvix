module cnt #(parameter W=4)(input clk, rst, en, output logic [W-1:0] c, output wire tc); assign tc = &c & en; always_ff @(posedge clk, posedge rst) if (rst) c<=0; else if (en) c<=c+1'b1; endmodule
module t(input clk, rst, en, output [11:0] c, output logic [3:0] k); wire [3:0] t_; assign t_[0]=en; for (genvar i=0;i<3;i++) cnt u(clk, rst, t_[i], c[4*i+:4], t_[i+1]);
 always_ff @(posedge c[3] or posedge rst) if (rst) k<=0; else k<=k+1; endmodule
