module n1(input clk, input c, e, input [1:0] s, input signed [31:0] x, output logic signed [31:0] y, z, w, v, output logic signed [63:0] u);
 assign y = (c ? 32'sh80000000 : 32'sd5) / -32'sd1;
 assign z = 32'sh80000000 / (c ? -32'sd1 : 32'sd2);
 assign w = (c ? 32'sh80000000 : 32'sd9) / (c ? -32'sd1 : 32'sd3);
 logic signed [31:0] m [4]; initial begin m[0] = 32'sh80000000; m[1] = 7; m[2] = -9; m[3] = 1; end
 assign v = m[s] / -32'sd1;
 always_ff @(posedge clk) if (c) begin if (e) u <= 64'sh8000000000000000 / (c ? -64'sd1 : 64'(x)); else u <= 64'(x); end
endmodule
