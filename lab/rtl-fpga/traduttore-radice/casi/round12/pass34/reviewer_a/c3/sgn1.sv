module t(input clk, input [31:0] a, input signed [31:0] b, c, output logic y);
 always_ff @(posedge clk) if (a * a == 32'd15129) y <= b < c;
endmodule
