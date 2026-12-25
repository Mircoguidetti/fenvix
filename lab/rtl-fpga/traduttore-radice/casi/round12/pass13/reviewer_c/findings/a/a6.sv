module a6(input clk, input [3:0] a, output logic [3:0] q, r, input rst);
  initial begin q <= 4'd3; r = 1; end
  always_ff @(posedge clk or posedge rst) if (rst) begin q <= 0; end else q <= q + a;
  always_ff @(posedge clk) r <= r ^ q;
endmodule
