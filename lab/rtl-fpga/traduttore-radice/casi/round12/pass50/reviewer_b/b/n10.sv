// wire read between two = , with elements
module n10(input logic clk, input logic [3:0][7:0] a, input logic s, output logic [7:0] y, z, input logic [1:0] i);
  logic [7:0] m [4]; wire [7:0] w1 = m[1] + 8'd1; wire [7:0] w2 = m[i] ^ 8'h55;
  always_comb begin for (int k = 0; k < 4; k++) m[k] = a[k]; y = w1; if (s) m[1] = a[2]; z = w2; end
endmodule
