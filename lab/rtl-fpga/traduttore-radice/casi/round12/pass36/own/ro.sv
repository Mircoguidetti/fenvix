module ro(input clk, input [7:0] a, input [3:0] d, output logic [3:0] q); logic [3:0] t [0:255]; initial for (int i=0;i<256;i++) t[i]=i*7; always_ff @(posedge clk) t[3] <= d; assign q = t[a] ^ t[3]; endmodule
module rp(input clk, input [7:0] a, input [3:0] d, output logic [3:0] q); logic [3:0] t [0:255]; for (genvar i=0;i<100;i++) assign t[i] = a[i%5+:3] + i; assign q = t[a]; endmodule
