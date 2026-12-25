module ib5(input clk, input [2:0] i,j, input we, input [7:0] c, input [15:0] d, output logic [39:0] y, output logic z, w, output logic [63:0] q);
 logic [15:0] m[8]; always_ff @(posedge clk) if (we) m[i] <= d; wire [39:0] t = {32'(m[i]-m[j]), c};
 assign y = {32'(m[i] - m[j]), c}; assign z = t > 40'h8000000000; assign w = {32'(m[i]-m[j]), c} < 40'h100; assign q = {32'(m[i]-m[j]), c} >> 3;
endmodule
