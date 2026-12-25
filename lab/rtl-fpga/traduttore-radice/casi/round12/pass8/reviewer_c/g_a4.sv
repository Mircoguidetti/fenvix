module t(input clk, input [4:0] s, input [1:0] i, input signed [31:0] a, input [15:0] b, output logic [63:0] y, output logic [47:0] z, output logic [63:0] u, output logic c);
 logic [15:0] m[4]; always_ff @(posedge clk) m[i] <= b; // int in C++
 assign y = 64'(~(m[0] ^ m[i])) + 64'({32{a > 5}}); assign z = {b, {31{1'b0}}, m[1] == b} | 48'(-(a[0] == b[0])); assign u = {a, 32'(m[2]) - 32'(m[3])} >>> s; assign c = (33'(m[0] - m[1]) > 33'(b)) ^ ((m[1] + m[2]) >> 1 > b);
endmodule
