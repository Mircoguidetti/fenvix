module t05 (input logic clk, input logic [2047:0] d, input logic [10:0] sh, input logic l, a, input logic [7:0] ro, output logic [2047:0] q, q2, output logic [10:0] lz, output logic z, output logic [2047:0] m);
  always_ff @(posedge clk) begin q <= l ? d << sh : a ? $signed(d) >>> sh : d >> sh; q2 <= {d, d} >> {ro, 3'b0}; z <= d == 0; m <= (d & -d) - 1; end
  always_ff @(posedge clk) begin lz <= '0; for (int i = 0; i < 2048; i++) if (d[i]) lz <= 11'(2047 - i); end
endmodule
