module t(input clk, input go, input [3:0] d, output logic [3:0] r, output logic [3:0] n);
  logic [4:0] i;
  always_ff @(posedge clk) begin if (go) begin i = 0; while (i != {1'b0, r[3:0]}) begin i = i + 5'd1; r[3:0] <= r[3:0] + 4'd1; end end else r <= d; n <= n + 1; end
endmodule
