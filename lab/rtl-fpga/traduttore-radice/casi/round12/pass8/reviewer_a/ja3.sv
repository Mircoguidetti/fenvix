module ja3(input clk, input [2:0] i,j, input we, input [15:0] d, output logic [63:0] y, z, w);
 logic [15:0] m[8]; always_ff @(posedge clk) if (we) m[i] <= d; logic t; assign t = !m[i];
 assign y = 64'(~32'(t)); assign z = 64'(~32'(!m[i] ? m[j] : 16'(m[i]))); assign w = 64'(~32'(m[i] % 16'd7)); 
endmodule
