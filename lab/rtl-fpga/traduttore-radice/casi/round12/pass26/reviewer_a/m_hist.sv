module hist(input clk, rst, input [2:0] b, output logic [5:0][7:0] n); always_ff @(posedge clk) if (rst) n <= '0; else if (b < 6) n[b] <= n[b] + 1'b1; endmodule
