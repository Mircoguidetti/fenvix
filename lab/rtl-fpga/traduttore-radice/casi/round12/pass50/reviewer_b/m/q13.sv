module q13(input logic clk, input logic [3:0] a, output logic y, z);
  logic [15:0] h; always_ff @(posedge clk) h <= {h[14:0], ^a}; assign y = h ==? 16'b1??????????????1; assign z = $onehot0(a) & !$isunknown(a) | $onehot(h[3:0]);
endmodule
