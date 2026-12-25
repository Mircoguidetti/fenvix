module se_foreach_rev(input clk, input [7:0] a, output logic [7:0] q, output logic [2:0] z);
  logic [7:0] m [3:0];
  always_ff @(posedge clk) begin foreach (m[i]) m[i] = i == 0 ? a : m[i - 1]; q <= m[3]; z <= 0; foreach (a[i]) if (a[i]) z <= 3'(i); end
endmodule
