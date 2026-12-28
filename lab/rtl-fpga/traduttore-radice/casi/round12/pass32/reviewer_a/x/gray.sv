module t(input clk, input [2:0] n, input [0:15] v, output y, output z);
  assign y = v[n ^ ((n + 3'd1) >> 1)];
  wire [2:0] k = n ^ ((n + 3'd1) >> 1);
  assign z = v[k];
endmodule
