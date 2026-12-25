module t_gray_async(input clk,input [15:0] c,input [7:0] d,output [127:0] q);
for(genvar i=0;i<16;i++) begin logic [7:0] a,b; always_ff @(posedge c[i]) a<=d; always_ff @(posedge clk) b<=a; assign q[8*i+:8]=b; end
endmodule
