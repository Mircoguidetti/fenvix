//C clk=2
module ucase(input clk, input [7:0] a, output logic [2:0] y, output logic [3:0] w, output logic hit); always_comb begin y = 'x; hit = 0; for (int i = 0; i < 8 && !hit; i++) if (a[i]) begin y = i[2:0]; hit = 1; end end always_comb casex (a) 8'b1xxx_xxx1: w = 1; 8'bx1xx_xx1x: w = 2; 8'b0000_0000: w = 3; default: w = {a[3:0]}; endcase endmodule
