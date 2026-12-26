module w5(input clk, input [4:0][7:0] f, input [2:0] j, output logic [7:0] b); always_ff @(posedge clk) case(j) 5,6,7: b<=0; default: b<=f[j]; endcase endmodule
