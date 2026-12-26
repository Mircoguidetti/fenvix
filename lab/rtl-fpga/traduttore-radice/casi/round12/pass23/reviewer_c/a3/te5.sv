
module te5(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic int f(input logic [3:0] x); f=0; if(x inside {4'b1??0}) f=1; endfunction localparam K=f(4'b1010); assign y=K; assign e=1; endmodule 
