module ib7(input clk, input [7:0] a,b,c, output logic [31:0] y, z, w, output logic q, r);
 assign y = 32'($signed(-32'(a<b)) / 32'sd3); assign z = (~32'(a<b)) / 32'd7; assign w = {32{a<b}} % 32'(c); assign q = $signed({32{a<b}}) < $signed(32'(c)); assign r = (~32'(a<b)) > 32'(c);
endmodule
