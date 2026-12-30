module j1 (input clk, input [9:0] v, input [3:0] i, input [7:0] a, b, output logic [7:0] q, output logic y, output logic [7:0] z);
  always_ff @(posedge clk) begin q <= {7'd0, v[i]} + (a ^ b); if (v[i]) z <= a + b; else z <= a - b; end
  assign y = v[i] & (a < b);
endmodule
