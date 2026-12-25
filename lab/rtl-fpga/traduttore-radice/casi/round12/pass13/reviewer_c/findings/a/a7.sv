module a7(input clk, input [3:0] a, output logic [3:0] q);
  logic en; logic [3:0] t;
  initial en <= 1;
  always_latch if (en) t = a;
  always_ff @(posedge clk) begin q <= t; en <= a[0]; end
endmodule
