module v2(input clk, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
logic [3:0] rip = 4'hf; 
always @(posedge clk) rip[0] <= ~rip[0]; 
for (genvar i=1;i<4;i++) always @(negedge rip[i-1]) rip[i] <= ~rip[i];
always @(posedge rip[3]) q <= q + a; assign r = rip;
endmodule
