module p2(input clk, input signed [127:0] a3, input signed [30:0] a4, output logic signed [14:0] o2);
wire signed [2:0] w2 = a4 >> 1;
always_ff @(posedge clk) o2 <= (((2 ** a3) - w2) >>> 62);
endmodule
