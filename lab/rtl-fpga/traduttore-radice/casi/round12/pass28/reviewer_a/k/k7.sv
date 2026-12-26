module sub #(parameter logic [4:1] EN = 4'hf, parameter I = 0)(input a, output y); if (EN[I]) assign y = a; else assign y = 1; endmodule
module k7(input [15:0] a, output [3:0] y);
 for (genvar i = 0; i < 4; i++) sub #(4'b1010, i) s(a[i], y[i]);
endmodule
