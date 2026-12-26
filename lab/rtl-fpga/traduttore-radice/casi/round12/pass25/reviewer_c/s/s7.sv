module top(input clk, input x, input [7:0] d, output logic [7:0] q);
  always_ff @(posedge clk) begin automatic logic [7:0] t; if (x) t = d; q <= t; end
endmodule
