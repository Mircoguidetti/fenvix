module t(input clk, input [7:0] a, input [1:0] d, output logic [0:7][1:0] q); always_ff @(posedge clk) q[$signed(a[2:0])] <= d; endmodule
