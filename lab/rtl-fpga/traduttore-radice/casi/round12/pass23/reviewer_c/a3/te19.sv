
module te19(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic int f(input logic [3:0] x); casez(x) 4'b1???: f=3; default f=0; endcase endfunction logic [7:0] r=f(4'd9); assign y=r; assign e=3; endmodule 
