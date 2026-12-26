module sw1(input clk, input [2:0] s, input [7:0] a, b, output logic [7:0] q); always_comb priority casez (s) 3'b1??: q = a; 3'b01?: q = b; 3'b001: q = a ^ b; default: q = 0; endcase endmodule
