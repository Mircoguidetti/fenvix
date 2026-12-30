// the same, only one of the forms: logic
module g02(input logic clk, en, input logic [1:0] a, input logic [95:0] d, output logic [95:0] z);
  logic [95:0] n [4];
  always_comb begin for (int i = 0; i < 4; i++) n[i] = {d[63:0], d[95:64]} ^ 96'(i); n[n[a][1:0]] = d; z = n[a]; end
endmodule
