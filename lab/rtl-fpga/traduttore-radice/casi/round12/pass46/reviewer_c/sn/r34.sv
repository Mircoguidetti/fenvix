module r34(input clk, input [2:0] s, input [7:0] a, output logic [7:0] y); always_ff @(posedge clk) casez (s) 3'b1?0: y <= a; 3'b?11: y <= ~a; 3'b0z1: y <= a + 1; default: y <= 0; endcase endmodule
