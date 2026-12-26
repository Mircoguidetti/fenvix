module t_setrst(input clk, input r, s, input d, output logic q); always @(posedge clk or negedge r or negedge s) if (!r) q <= 0; else if (!s) q <= 1; else q <= d; endmodule
