// an element of 96 bits written with = at a place read from the same array, in logic, in a latch, in a clocked process and through a function
module g01(input logic clk, en, input logic [1:0] a, input logic [95:0] d, input logic [3:0] w, output logic [95:0] y, z, u);
  logic [95:0] m [4], n [4], l [4];
  always_ff @(posedge clk) begin if (w == 1) m[a] = d; else if (w == 2) m[m[a][1:0]] = d; y <= m[a]; end
  always_comb begin for (int i = 0; i < 4; i++) n[i] = {d[63:0], d[95:64]} ^ 96'(i); n[n[a][1:0]] = d; z = n[a]; end
  always_latch if (en) begin l[0] = d; l[1] = ~d; l[2] = d << 7; l[3] = d >> 3; l[l[a][1:0]] = d ^ 96'h123456789abcdef; end
  assign u = l[a];
endmodule
