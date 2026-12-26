module qr1(input [15:0] d, output [15:0] o); assign o=d; endmodule
module tr1(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [15:0] o; qr1 u(8'({<<{a[7:0]}}),o); assign y=o; assign e={a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7]}; endmodule 
