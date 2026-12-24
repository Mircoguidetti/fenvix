module w4(input clk, input c, input [3:0] a, b, output logic [3:0] y);
  logic [3:0] acc; always @* begin if (c) acc = a; y = acc + 1; acc = b; end
endmodule
