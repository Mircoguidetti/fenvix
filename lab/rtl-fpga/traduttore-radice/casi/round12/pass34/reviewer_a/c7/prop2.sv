module t(input clk, rst, input [3:0] d, output logic [3:0] q, output logic e); assert property (@(posedge clk) disable iff (rst) d != 3) else e <= ~e; always_ff @(posedge clk) q <= d; endmodule
