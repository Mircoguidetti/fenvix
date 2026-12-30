module icg (input ck, en, te, output gck); reg l; always_latch if (!ck) l = en | te; assign gck = ck & l; endmodule
module cg (input clk, rst_n, te, input [3:0] en, input [3:0][7:0] d, output logic [3:0][7:0] q, output logic [9:0] s, output logic half, output logic [7:0] slow);
 wire [3:0] g; icg u[3:0] (.ck(clk), .en(en), .te(te), .gck(g));
 for (genvar i=0;i<4;i++) always_ff @(posedge g[i] or negedge rst_n) if (!rst_n) q[i] <= 8'(i); else q[i] <= d[i] + (i ? q[(i+3)%4] : 8'd1);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) half <= 0; else half <= ~half;
 always_ff @(posedge half) slow <= slow + q[0]; always_ff @(negedge clk) s <= q[0] + q[1] + q[2] + q[3];
endmodule
