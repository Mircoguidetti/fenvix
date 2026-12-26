package p3; function automatic int f(input logic [3:0] x); casez(x) 4'b1???: f=3; 4'b01??: f=2; default f=0; endcase endfunction endpackage
module te3(input clk, en, input [15:0] a, b, output logic [63:0] y, e); if(p3::f(4'b1010)==3) assign y=1; else assign y=0; assign e=1; endmodule 
