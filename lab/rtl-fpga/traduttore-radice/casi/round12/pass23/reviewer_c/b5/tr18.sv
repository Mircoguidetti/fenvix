module qr18(input [15:0] d, output [15:0] o); assign o=d; endmodule
module tr18(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire [15:0] o; qr18 u({<<{a[7:0]}},o); assign y=o; assign e={a[0],a[1],a[2],a[3],a[4],a[5],a[6],a[7],8'h0}; endmodule 
