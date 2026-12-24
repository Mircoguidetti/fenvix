module p5(input clk, input [7:0] d, input [2:0] k, output logic [7:0] q, output logic [7:0] r);
  logic [7:0] c;
  always_ff @(posedge clk) begin int j; j = k; do begin c <= c + 1; if (j[0]) r <= c; j++; q <= r; end while (j < 6); end
endmodule
