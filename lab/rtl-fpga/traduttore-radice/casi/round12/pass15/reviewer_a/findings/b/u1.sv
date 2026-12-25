module t(input clk, input [3:0] q, input [2:0] p, input [7:0] d, output logic [7:0] o); logic [7:0] m[8:15]; always_ff @(posedge clk) m[q+10] <= d; assign o=m[{1'b1,p}]; endmodule
