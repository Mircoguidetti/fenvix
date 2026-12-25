module d2(input clk, input [7:0] a, b, c, input [1:0] s, output logic [7:0] y);
  logic [7:0] m [3]; assign m[0] = a, m[1] = b, m[2] = c;
  always_comb begin y = 0;
    for (int i = 0; i < 3; i++) for (int j = 0; j < 3; j++) y = y + m[i] / m[j];
  end
endmodule
