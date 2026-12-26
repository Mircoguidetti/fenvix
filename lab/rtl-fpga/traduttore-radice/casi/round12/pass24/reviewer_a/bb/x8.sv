module x8(input clk, input [7:0] d, output logic [7:0] o, output e1);
localparam int N = 3; if (N > 2) begin : g localparam int N = 5; assign e1 = N != 5; logic [N-1:0] r; always_ff @(posedge clk) r <= d; assign o = r; end endmodule
