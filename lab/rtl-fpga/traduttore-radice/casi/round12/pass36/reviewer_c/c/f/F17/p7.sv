module t(input logic clk, input logic [7:0] d, output logic [7:0] q); always_ff @(posedge clk) begin q <= d; if (d == 3) $write("x"); end initial begin $timeformat(-9, 2, "ns", 8); end endmodule
