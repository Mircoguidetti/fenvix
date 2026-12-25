module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m[8]; for (genvar i=0;i<8;i++) always_ff @(posedge clk) if (p==i) m[(i*3)/2] <= d; assign o=m[p]; endmodule
