module y6(input clk, input a, output logic [3:0] y, output logic [3:0] z); wire w = a & !a; always @(w) y <= 4'd5; always @(w) z = a ? 4'd3 : 4'd9; endmodule
