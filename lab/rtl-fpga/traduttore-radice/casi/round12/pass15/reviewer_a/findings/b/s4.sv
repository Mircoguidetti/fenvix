module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m[8]; always_ff @(posedge clk) m[{1'b0,p}+4'd1] <= d; assign o=m[p]; endmodule
