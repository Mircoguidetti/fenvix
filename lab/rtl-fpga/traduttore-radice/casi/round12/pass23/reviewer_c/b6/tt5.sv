module p5 #(parameter A=0)(input [7:0] i,output o); assign o=$signed(i)<A; endmodule
module tt5(input clk, en, input [15:0] a, b, output logic [63:0] y, e); wire o,q; p5 #(.A(8'sd5)) u(a[7:0],o); p5 #(.A(8'd5)) v(a[7:0],q); assign y={o,q}; assign e={$signed(a[7:0])<8'sd5,a[7:0]<8'd5}; endmodule 
