module i5(input clk, input [7:0] d, input g, output logic [7:0] q);
  logic [3:0] m;
  always_latch if (!clk) begin m[1:0] = d[1:0]; if (g) m[3:2] = d[3:2]; end
  always_ff @(posedge clk) q <= {m, m};
endmodule
