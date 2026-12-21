module q(input clk, input c, output logic [3:0] \u , output [3:0] o1); if (0) begin : g wire [3:0] w; assign w = u; end
  logic [3:0] p = 4'd0;
  always_ff @(posedge clk) if (c) u <= 4'd4;
  always @(posedge clk) p <= p + 4'd1;
  assign o1 = p;
endmodule
