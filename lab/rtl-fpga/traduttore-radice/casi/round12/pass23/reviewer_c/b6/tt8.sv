typedef struct packed {logic [3:0] a,b;} s8; typedef struct packed {logic [1:0] a; logic [5:0] b;} r8; module p8 #(parameter type T=s8)(input T i, output [7:0] o); assign o=i.a; endmodule
module tt8(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [7:0] o,q; p8 u(a[7:0],o); p8 #(.T(r8)) v(a[7:0],q); assign y={o,q}; assign e={4'd0,a[7:4],6'd0,a[7:6]}; endmodule 
