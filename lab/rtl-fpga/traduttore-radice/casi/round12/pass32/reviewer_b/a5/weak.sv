module weak(input clk, input e, input [3:0] a, output [3:0] y, output tri0 z, output [1:0] o); assign (strong1,weak0) y=a; assign z=e?a[0]:1'bz; pullup(o[0]); assign o[1]=1'b1; endmodule
