module t(input clk, input [7:0] a, output logic [7:0] q); task put(input [7:0] x); q <= x; endtask always_ff @(posedge clk) begin put(a); if (a[0]) put(a+1); end endmodule
