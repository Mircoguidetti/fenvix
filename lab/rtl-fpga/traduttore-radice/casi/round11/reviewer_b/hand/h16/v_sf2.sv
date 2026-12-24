//C clk=2
module v_sf2(input clk, input [7:0] d, input [7:0] e, output reg [7:0] y, output reg [7:0] z); function automatic [7:0] f(input [7:0] x); reg [7:0] t; begin if (x[0]) t = x; f = t ^ 8'h0f; end endfunction always @* begin y = f(d); z = f(e) + f(d); end endmodule
