module m(input clk, input en = 1, output logic [3:0] q);
  logic [3:0] r = 5;
  generate if (1) begin : g initial if (!en) r = 7; end endgenerate
  always_ff @(posedge clk) r <= r + 1; assign q = r;
endmodule
module t(input clk, input en, output [3:0] q);
  m u(.clk(clk), .en(en), .q(q));
endmodule
