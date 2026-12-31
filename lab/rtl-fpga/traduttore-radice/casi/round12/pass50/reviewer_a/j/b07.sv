module t(input clk, rst, input [2:0] s, output logic p, output logic [7:0] c);
 logic d2, d3a, d3b; logic [1:0] k; always_ff @(posedge clk) if (rst) k<=0; else k <= k==2?0:k+1; always_ff @(posedge clk) d3a<=k==0; always_ff @(negedge clk) d3b<=d3a; assign p = d3a|d3b;
 always_ff @(posedge p or posedge rst) if (rst) c<=0; else c<=c+8'(s);
endmodule
