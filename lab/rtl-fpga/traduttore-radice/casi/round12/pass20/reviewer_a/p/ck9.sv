
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
wire [1:0] k = {clk, clk}; logic [7:0] x; for (genvar i = 0; i < 2; i++) always_ff @(posedge k[i]) x[i*4 +: 4] <= a[i*4 +: 4]; logic [7:0] y; always_ff @(posedge clk) y <= a; assign o = x; assign e = y;
endmodule
