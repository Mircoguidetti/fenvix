module m2(input en, input [7:0] d, input clk, output logic q, output logic [2:0] w);
 logic m [0:17000]; logic h;
 always_latch if (en) begin m[5]=d[0]; m[17000]=d[1]; m[9]=d[2]; end
 always_ff @(posedge clk) h<=m[5]; assign q=h; assign w={m[17000],m[9],m[16999]};
endmodule
