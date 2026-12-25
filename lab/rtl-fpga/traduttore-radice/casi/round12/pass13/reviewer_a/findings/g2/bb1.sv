module bb1(input clk, input [2:0] a, input [31:0] d, output logic [31:0] y, output [7:0] q);
 logic [31:0] m [0:3]; logic [7:0] p; 
 always_comb begin p[2:0] = a; m[0] = 0; m[1] = d; m[2] = d; m[3] = 1; m[p[2:0]] = 5; p[7:3] = m[1][4:0]; end
 always_ff @(posedge clk) y <= m[a[1:0]] + p; assign q = p;
endmodule
