interface i14 #(parameter N=4); function automatic int f(input logic [3:0] x); casez(x) 4'b1???: f=3; default f=0; endcase endfunction localparam K=f(4'd9); logic [7:0] v; assign v=K; endinterface
module te14(input clk, en, input [15:0] a, b, output logic [63:0] y, e); i14 u(); assign y=u.v; assign e=3; endmodule 
