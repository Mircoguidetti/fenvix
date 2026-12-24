module M1_nibbles(input clk, input [1:0] a, input [15:0] d, output logic [7:0] y);
  logic [7:0] t [0:3];
  always_comb begin
    for (int i = 0; i < 4; i++) begin t[i][3:0] = d[4*i +: 4]; t[i][7:4] = 4'(i); end
    y = t[a];
  end
endmodule
