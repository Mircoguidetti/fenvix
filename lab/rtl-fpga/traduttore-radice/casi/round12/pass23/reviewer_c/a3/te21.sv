module x21(output [7:0] o); assign o=1; endmodule
module te21(input clk, en, input [15:0] a, b, output logic [63:0] y, e); function automatic int f(input logic [3:0] x); casez(x) 4'b1???: f=2; default f=0; endcase endfunction wire [2:0][7:0] o; x21 u[f(4'd9):0](o); assign y=o; assign e=24'h010101; endmodule 
