module t #(parameter N=8)(input clk, input [7:0] d, output logic [7:0] o0,o1,o7); logic [7:0] m[8]; always @(posedge clk) m[N+1] <= d; assign o0=m[0]; assign o1=m[1]; assign o7=m[7]; endmodule
