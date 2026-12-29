// a delay line of bytes in one packed vector, border by assign; at the end of a frame of 4096 words a marker goes in
module e1(input clk, input rst, input [7:0] in, output logic [7:0] q);
 logic [15:0][7:0] p; logic [11:0] n; assign p[0]=in;
 always_ff @(posedge clk) if (rst) n<=0; else n<=n+1;
 for (genvar i=0;i<15;i++) always_ff @(posedge clk) p[i+1] <= n==12'd4000 ? 8'hff : p[i];
 always_ff @(posedge clk) q<=p[15];
endmodule
