module t(input signed [3:0] s, output logic [3:0] o);
 always_comb casez (s) 8'b0000_1???: o = 1; 8'b1111_1???: o = 2; default: o = 3; endcase
endmodule
