// P ==? 4'b1??0
module t #(parameter logic [3:0] P = 4'b1010, parameter logic [7:0] CFG = 8'h3c)(input clk, input [7:0] a, output logic [7:0] y);
  if (P ==? 4'b1??0) assign y = a; else assign y = ~a;
endmodule
