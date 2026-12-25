module t_zc(input clk, input a, output logic o); always_ff @(posedge clk) if (a !== 1'bz && a !== 1'bx) o <= a; endmodule
