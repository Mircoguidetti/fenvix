module ic4(input clk, input [7:0] a,b, input [5:0] s, input [31:0] e, output logic [63:0] y, z, w, output logic [95:0] v);
 assign y = 64'(~32'(a<b)) << s; assign z = {e, ~32'(a<b)} >> s; assign w = {~32'(a<b), e} ; assign v = {e, ~32'(a<b), e};
endmodule
