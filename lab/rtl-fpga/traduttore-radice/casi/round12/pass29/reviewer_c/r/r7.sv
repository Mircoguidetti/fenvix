module r7(input clk, input [1:0] w, input [1:0] a, input [7:0] d, output logic [7:0] q, q2);
 logic [7:0] m [2:1][3:302];
 initial begin m[1] = '{default: 8'h11}; m[2] = '{default: 8'h22}; end
 always @(posedge clk) begin q <= m[1][a+3]; q2 <= m[2][{w,a}+4]; m[2][a+4] <= d; if (w == 1) m[1] <= m[2]; end
endmodule
