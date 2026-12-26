//C clk=2
module l6(input clk, input [9:0] x, input [9:0] y, input d, output logic [63:0] w);
 always_ff @(posedge clk) if (x < 8 && y < 8) w[y * 8 + x] <= d;
endmodule
