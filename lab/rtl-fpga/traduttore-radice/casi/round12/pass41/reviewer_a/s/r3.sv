module r3(input logic clk, input logic [7:0] n, output logic [15:0] r, output logic signed [15:0] s, t); // reciprocal by a table, rounding and shifts
  function automatic logic [15:0] rec(input int k); return k == 0 ? 16'hffff : 16'((65536 + k / 2) / k); endfunction logic [15:0] tb [256]; initial foreach (tb[i]) tb[i] = rec(i);
  always_ff @(posedge clk) begin r <= tb[n]; s <= $signed({1'b0, n}) - 16'sd100 >>> 1; t <= -$signed({8'b0, n}) / 16'sd7 + $signed(n) % 8'sd5; end endmodule
