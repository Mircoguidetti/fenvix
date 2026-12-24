module f16_const_casez(input clk, input [7:0] a, output reg [7:0] q); function automatic [7:0] f(input [2:0] x); casez (x) 3'b1??: f = 1; 3'b01?: f = 2; default: f = 3; endcase endfunction always @(posedge clk) q <= a + f(3'd3) + f(3'd4) * f(3'd0);
endmodule
