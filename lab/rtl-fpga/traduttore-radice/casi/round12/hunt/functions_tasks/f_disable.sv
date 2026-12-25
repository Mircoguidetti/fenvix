module f_disable(input clk, input [7:0] d, output logic [3:0] n);
  always_ff @(posedge clk) begin : blk n = 0; for (int i = 0; i < 8; i++) begin : it if (d[i]) disable it; n = n + 1; if (n == 5) disable blk; end n = n | 4'd8; end
endmodule
