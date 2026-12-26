module bq(input clk, input [2:0] g, input [1:0] w, input u, input [1:0] f, input [3:0] c, output logic [4:0] x, y, z, v, output [1:0] s, output [7:0] t);
always_comb begin x = c; x <<= ~ (g ? w + u : f != 0); y = c; y = y << ~(w + u); z = c; z <<= ~(w+u); v = c; v = v << ~(g ? w : f != 0); end
assign s = ~(g ? w + u : f != 0); assign t = 8'd1 << ~(w + u);
endmodule
