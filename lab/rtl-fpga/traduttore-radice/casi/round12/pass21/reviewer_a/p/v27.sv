
module t(input clk, input logic c, input logic [31:0] s, input logic [7:0] a, b, output logic [31:0] g, h);
  always_comb begin g=0; unique if (a[0]&&!a[1]) g=1; else if (a[1]&&!a[2]) g=2; end always_comb begin h=0; if (a[0]&&!a[1]) h=1; else if (a[1]&&!a[2]) h=2; end
endmodule
