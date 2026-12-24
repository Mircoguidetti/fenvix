module m3(input clk, input [7:0] d, input [2:0] n, output logic [3:0][7:0] s);
  always_ff @(posedge clk)
    for (int i = 0; i < 4; i++) begin s[i] <= i == 0 ? d : s[i-1]; if (i == n) break; end
endmodule
