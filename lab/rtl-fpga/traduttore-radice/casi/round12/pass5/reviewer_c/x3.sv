module x3(input clk, input [7:0] len, input [255:0] d, output logic [8:0] n);
  always_ff @(posedge clk) begin int c; c = 0; for (int i = 0; i < len; i++) begin if (d[i]) c = c + 1; if (c > 100) break; end n <= c[8:0]; end
endmodule
