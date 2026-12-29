module t(input clk, input [3:0] d, output [3:0] o, z, output logic [3:0] o2);
  localparam zero = 1'b0; logic [3:0] w;
  initial w <= 4'd6;
  always_ff @(posedge clk) w[1:0] <= d[1:0];
  logic [3:0] r; always_ff @(posedge clk) r <= r ^ w; assign o = r;
endmodule
