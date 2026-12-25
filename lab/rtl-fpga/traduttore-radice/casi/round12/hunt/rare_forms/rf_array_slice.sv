module rf_array_slice(input clk, input [7:0] a, output logic [7:0] q, r);
  logic [7:0] m [0:5], n [5:0];
  always_ff @(posedge clk) begin m[0] <= a; m[1:5] <= m[0:4]; n[5:3] <= n[3:1]; n[2:0] <= m[3:5]; q <= m[5]; r <= n[5] ^ n[0]; end
endmodule
