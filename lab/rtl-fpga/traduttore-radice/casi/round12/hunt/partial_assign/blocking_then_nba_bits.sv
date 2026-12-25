module blocking_then_nba_bits(input clk, input [7:0] d, output logic [7:0] q, r);
  always_ff @(posedge clk) begin r = d; r[3] = r[0] ^ r[7]; q[3:0] <= r[4:1]; r[7:4] = r[3:0]; q[7:4] <= r[7:4]; end
endmodule
