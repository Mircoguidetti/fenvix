module t(input clk, input [7:0] d, output logic [7:0] o); always_ff @(posedge clk) priority case (1'b1) d[0]: o <= 1; d[1]: o <= 2; d[2]: o <= 4; default: o <= o; endcase endmodule
