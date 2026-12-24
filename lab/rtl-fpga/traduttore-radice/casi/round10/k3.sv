module k3(input clk, input [5:0] n, input [7:0] d, output reg [7:0] y);
  reg half = 0; always @(posedge clk) half <= ~half;
  reg [32:0] q; always @(posedge half) q <= 33'd2 ** n;
  always @(posedge clk) if (q[0]) y <= d;
endmodule
