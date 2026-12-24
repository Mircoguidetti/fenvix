module p8(input clk, input [7:0] d, input [2:0] k, output logic [7:0] q, output logic [7:0] r, output [7:0] w);
  logic [7:0] c; wire [7:0] inv = ~c;
  function automatic [7:0] f(input [7:0] x, input int n); f = x; for (int i=0;i<n;i++) f = {f[6:0], ^(f & inv)}; endfunction
  always_ff @(posedge clk) begin for (int i = 0, j = k; i < 3; i++, j++) begin if (d[j[2:0]]) c <= f(c, i); else if (i == 2) c <= c + 1; end end
  always_ff @(negedge clk) begin int j; j = k; while (j != 0) begin r[j] <= r[j-1] ^ c[j]; j--; end r[0] <= d[0]; end
  assign q = c; assign w = f(d, 2);
endmodule
