module x8(inout o, input i,n); assign o=n?i:1'bz; endmodule
module tz8(input clk, en, input [15:0] a, b, output logic [63:0] y, e); tri1 w; x8 u(w,a[0],en); x8 v(w,a[1],~en&b[0]); assign y=w; assign e=en?a[0]:b[0]?a[1]:1; endmodule 
