module ua5(input clk, input [2:0] i, j, input we, input [15:0] d, output logic [15:0] y, output logic [31:0] z, output logic q);
 logic [15:0] m[8]; always_ff @(posedge clk) if (we) m[i] <= d;
 function automatic [31:0] sub(input [15:0] a, b); return a - b; endfunction
 assign y = 16'(sub(m[i], m[j]) >> 16); assign z = sub(m[i], m[j]) >> 1; assign q = 1'(sub(m[i], m[j]) >> 31);
endmodule
