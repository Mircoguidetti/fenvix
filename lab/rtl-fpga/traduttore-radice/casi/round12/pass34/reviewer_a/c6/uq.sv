module t(input clk, input [3:0] d, output logic [3:0] q); always_ff @(posedge clk) unique case (1'b1) d[0]: q <= 1; d[1]: q <= 2; d[2]: q <= 4; endcase endmodule
