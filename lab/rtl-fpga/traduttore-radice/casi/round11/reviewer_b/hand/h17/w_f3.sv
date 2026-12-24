//C clk=2
module w_f3(input clk, input [3:0] d, input [3:0] e, output reg [3:0] z, output reg [3:0] y); function [3:0] f(input [3:0] x); case (x[2:0]) 0: f = 1; 1: f = 2; 3: f = 9; 6: f = x; endcase endfunction always @(posedge clk) begin z <= f(d); y <= f(e); end endmodule
