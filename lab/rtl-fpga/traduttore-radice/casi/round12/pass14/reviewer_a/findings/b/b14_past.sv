module t(input clk, input [7:0] d, output logic [7:0] q, output logic e); always_ff @(posedge clk) begin q <= $past(d,2); e <= $rose(d[0]) | $stable(d[7:4]); end endmodule
