module ja5(input clk, input [2:0] i,j, input we, input [15:0] d, output logic [63:0] y, z, w);
 logic m[8]; always_ff @(posedge clk) if (we) m[i] <= d[0];
 assign y = {{32{m[i]}}, d}; assign z = 64'({32{m[j]}}) ^ 64'({32{!m[i]}}); assign w = {{31{m[i]}}, m[j], 8'h3};
endmodule
