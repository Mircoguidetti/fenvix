module m1(input clk, input signed [3:0] a, w, input [8:0] h, output logic signed [8:0] p);
always_ff @(posedge clk) p <= $signed(h) + a * w;
endmodule
