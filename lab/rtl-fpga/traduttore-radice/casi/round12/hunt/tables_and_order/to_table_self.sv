module to_table_self(input clk, input [1:0] a, output logic [3:0] n, m);
  always_ff @(posedge clk) begin if (n > 9) n <= 0; else if (a == 1) n <= n + 1; else if (a == 2) n <= n + 3; else if (a == 3 && n != 0) n <= n - 1; if (n[0] ^ m[1]) m <= {m[2:0], a[0]}; else if (n == 4) m <= 9; end
endmodule
