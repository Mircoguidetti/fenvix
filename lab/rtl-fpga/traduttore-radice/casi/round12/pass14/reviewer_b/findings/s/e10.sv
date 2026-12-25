module t_e10(input [7:0] a, output [7:0] y); wire [7:0] #3 y1; specify (a => y) = (2, 3); endspecify assign #(2,4) y = a; endmodule
