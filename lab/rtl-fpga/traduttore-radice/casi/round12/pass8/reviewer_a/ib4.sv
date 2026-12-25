module ib4(input clk, input [7:0] a,b,c, output logic [47:0] y, output logic z, w, q);
 assign y = {{32{a<b}}, c, 8'h11}; assign z = {{32{a<b}}, c} == {32'hffffffff, 8'(c)}; assign w = {{32{a<b}}, c} > 40'd1000; assign q = ^{{32{a<b}}, c};
endmodule
