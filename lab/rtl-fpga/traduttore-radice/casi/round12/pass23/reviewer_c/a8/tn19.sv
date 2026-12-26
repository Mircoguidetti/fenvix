
module tn19(input clk, en, input [15:0] a, b, output logic [63:0] y, e); always_comb case(a[7:0]+b[7:0]) 9'h1f0: y=1; 8'h10: y=2; default y=3; endcase logic [8:0] z; assign z=9'(a[7:0])+9'(b[7:0]); assign e=z==9'h1f0?1:z==9'h10?2:3; endmodule 
