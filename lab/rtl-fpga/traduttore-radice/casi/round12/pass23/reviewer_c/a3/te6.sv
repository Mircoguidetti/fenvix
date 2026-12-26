
module te6(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic int f(input logic [3:0] x); case(x) inside 4'b1??0: f=1; [4'd1:4'd3]: f=2; default: f=0; endcase endfunction localparam K=f(4'b1010)*10+f(4'd2); assign y=K; assign e=12; endmodule 
