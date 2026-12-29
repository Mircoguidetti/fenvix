module m3(input en, input [7:0] d, input clk, output logic q, output logic [2:0] w);
 logic [7:0] m [0:17000]; logic h;
 always_latch if (en) begin m[5]=d; m[17000][3:0]=d[4:1]; m[9]=d+1; end
 always_ff @(posedge clk) h<=^m[5]; assign q=h; assign w={m[17000][0],m[9][1],m[16999][0]};
endmodule
