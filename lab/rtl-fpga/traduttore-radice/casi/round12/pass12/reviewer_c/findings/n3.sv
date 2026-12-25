module n3(input clk, input [7:0] d, input [6:0] k, input h, output logic [7:0] y, output logic [7:0] z);
  logic [7:0] p [128]; logic [6:0] c;
  always_ff @(posedge clk) for (int i = 0; i < 100; i++) begin c <= c + 1; p[c] <= p[c] ^ d ^ 8'(i); end
  assign y = p[k]; assign z = 8'(c);
endmodule
