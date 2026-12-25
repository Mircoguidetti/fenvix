module t_zd(input clk, input a, output logic o); always_ff @(posedge clk) o <= {a, 1'b1} === {1'bz, 1'b1}; endmodule
