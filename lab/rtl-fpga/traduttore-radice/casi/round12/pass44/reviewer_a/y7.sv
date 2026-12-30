module y7(input clk, input [1:0] op, input [7:0] a, output logic [7:0] w); wire [7:0] k0 = 8'h5a; wire [3:0] lim = 4'd3; always_comb if (op==3) w = 'x; else w = {a[3:0], lim}; endmodule
