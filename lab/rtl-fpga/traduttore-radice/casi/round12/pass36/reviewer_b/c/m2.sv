module m2(input clk, input [3:0] a, input signed [3:0] w, input signed [8:0] h, output logic signed [8:0] p);
always_ff @(posedge clk) p <= h + $signed({1'b0,a}) * w;
endmodule
