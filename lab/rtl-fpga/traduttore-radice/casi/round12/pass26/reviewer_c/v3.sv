module v3(input clk, input [7:0] a, output logic [7:0] q, output logic [7:0] r);
logic [3:0] rip = 4'hf; 
always @(posedge clk) rip[0] = ~rip[0]; 
for (genvar i=1;i<4;i++) begin logic z; always @(negedge rip[i-1]) begin z = ~rip[i]; rip[i] = z; end end
always @(posedge rip[3]) q <= q + a; assign r = rip;
endmodule
