module kk(input w, rst, output logic [7:0] y); always @(w or negedge rst) y = 5; endmodule module m6(input a, output [7:0] y0); kk u0(1'b1, 1'b1, y0); endmodule
