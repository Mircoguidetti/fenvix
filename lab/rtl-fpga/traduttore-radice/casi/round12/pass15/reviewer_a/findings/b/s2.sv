module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m[8]; always_ff @(posedge clk) for (int i=0;i<8;i++) if (p==i) m[(i+1)/1] <= d; assign o=m[p]; endmodule
