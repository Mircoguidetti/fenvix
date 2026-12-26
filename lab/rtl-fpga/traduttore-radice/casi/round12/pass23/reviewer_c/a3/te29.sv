
module te29(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic int f(input logic [3:0] x); casez(x) 4'b1???: f=3; default f=0; endcase endfunction for(genvar i=0;i<f(4'd9);i++) assign y[i]=1; assign y[63:3]=0; assign e=7; endmodule 
