module ib8(input clk, input [2:0] i,j, input we, input [15:0] d, input [31:0] e, output logic [31:0] y, z, w, output logic [63:0] q);
 logic [15:0] m[8]; always_ff @(posedge clk) if (we) m[i] <= d;
 assign y = $countones(m[i]-32'(m[j])); assign z = 32'(m[i]*m[j]) >> 4; assign w = 32'(m[i]*m[j]) / 32'(m[i]); assign q = 64'(32'(m[i]*m[j]) >> 1);
endmodule
