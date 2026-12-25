typedef struct packed {logic [3:0] f, g;} st;
module d7(input clk, input st s, input [3:0] a, output logic [3:0] y);
  always @(s.f) y = y + a;
endmodule
