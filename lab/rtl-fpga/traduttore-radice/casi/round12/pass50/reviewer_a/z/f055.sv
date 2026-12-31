module t(input clk, input [7:0] a, output logic [7:0] y);
 always_ff @(posedge clk) begin int k; k = k + 1; y <= a + 8'(k); end
endmodule
