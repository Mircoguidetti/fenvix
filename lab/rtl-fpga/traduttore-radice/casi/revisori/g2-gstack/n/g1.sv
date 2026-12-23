module s(input logic clk, input logic a, output logic o); logic r; always_ff @(posedge clk) r <= a; assign o = r; endmodule
module q(input logic clk, input logic [3:0] a, output logic [3:0] o, output logic [3:0] p);
  for (genvar i = 0; i < 2; i++) begin : g
    for (genvar j = 0; j < 2; j++) begin : h logic k; always_ff @(posedge clk) k <= a[i*2+j]; s u(.clk, .a(k), .o(o[i*2+j])); end
  end
  generate if (1) begin logic [3:0] w; always_ff @(posedge clk) w <= a; assign p = w; end endgenerate
  always_ff @(posedge clk) begin : blk logic [3:0] loc; loc = a; end
endmodule
