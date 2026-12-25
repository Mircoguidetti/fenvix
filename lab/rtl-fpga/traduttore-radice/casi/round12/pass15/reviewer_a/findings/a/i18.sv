module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m[6]; always_ff @(posedge clk) m[p] <= d; assign o=p<6?m[p]:0; endmodule
