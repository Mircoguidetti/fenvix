module t_uniq(input clk, input [3:0] a, output logic [3:0] o); always_comb unique casez (a) 4'b1???: o = 1; 4'b01??: o = 2; 4'b001?: o = 3; default: o = {a[0], 3'b0}; endcase endmodule
