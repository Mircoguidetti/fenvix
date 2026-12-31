module t(input clk, input [7:0] a, output logic [7:0] y);
 always_ff @(posedge clk iff a[0]) y <= a;
endmodule
