module cs4(input clk, input [3:0] a, output logic [3:0] y, output logic [3:0] z);
 parameter P = 1; wire on = P; always @(posedge clk or posedge on) if (on) y <= 4'd9; else y <= a; always_ff @(posedge clk) z <= z + y;
endmodule
