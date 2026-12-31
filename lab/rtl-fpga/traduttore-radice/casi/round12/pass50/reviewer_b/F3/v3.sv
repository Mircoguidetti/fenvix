module v3(input logic clk, input logic pg, input logic [5:0] base, off, input logic [7:0] d, input logic we, output logic [191:0] q);
  logic [23:0][7:0] m [2];
  always_ff @(posedge clk) begin if (we) for (int i = 0; i < 2; i++) begin int p; p = int'(base) - int'(off) + i; if (p >= 0 && p < 24) m[pg][p] <= d + i; end q <= m[~pg]; end
endmodule
