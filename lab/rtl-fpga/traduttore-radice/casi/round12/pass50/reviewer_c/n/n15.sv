module n15 (input clk, input [15:0] d, input [31:0] k, output logic [15:0] q); typedef logic signed [15:0] t; localparam type T = t;
  function automatic t f(t a, t b); return a + b; endfunction
  logic [$left(d):0] kk; T g; always_ff @(posedge clk) begin g <= T'({d[15:8], d[7:0]}); kk <= d; q <= f(k[15:0], g) ^ T'(kk[$bits(kk)-1 -: 4]); end endmodule
