module m2(input clk, input [7:0] d, input [2:0] n, output logic [7:0] s [0:3]);
  always_ff @(posedge clk)
    for (int i = 0; i < 4 && i <= n; i++) s[i] <= i == 0 ? d : s[i-1];
endmodule
