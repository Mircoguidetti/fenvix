module l1(input clk, input [3:0] a, output logic [3:0] q, r, z);
  wire hi = 1; 
  logic x; always @(posedge hi) x <= 1;
  initial z = hi ? 4'd3 : 4'd9;
  always_ff @(posedge clk) begin if (x) r <= a; q <= q + z; end
endmodule
