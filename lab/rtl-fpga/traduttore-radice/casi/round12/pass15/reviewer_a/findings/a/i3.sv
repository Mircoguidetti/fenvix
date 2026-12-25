module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); localparam A = 9; logic [7:0] m[8]; always_ff @(posedge clk) m[A] <= d; assign o=m[p]; endmodule
