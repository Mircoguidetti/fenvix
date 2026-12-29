module t(input clk, input [3:0] d, output logic [3:0] y, output logic [3:0] z); task tk; #1 y <= d; endtask always @(posedge clk) begin z <= d; y <= #2 d; end endmodule
