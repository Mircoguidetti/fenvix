module t(input clk, input [7:0] a, output logic [7:0] y);
 always_ff @(posedge clk) {y[3:0], y[7:4]} <= {a[0], a} >> 1;
endmodule
