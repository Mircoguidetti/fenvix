module t(input clk, input a, output reg o);
always @(posedge clk) o <= a;
`ifdef TIMING
specify (clk => o) = 1; endspecify
`endif
endmodule
