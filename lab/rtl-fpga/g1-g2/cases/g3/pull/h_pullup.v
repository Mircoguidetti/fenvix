module a(input clk,input d,output y,output r); reg q; always @(posedge clk) q<=d; assign r=q; pullup(y); endmodule
