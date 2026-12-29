module t(input clk, rst, req, gnt, input [3:0] d, output logic [3:0] q); assert property (@(posedge clk) disable iff (rst) req |=> gnt); always_ff @(posedge clk) q <= d; endmodule
