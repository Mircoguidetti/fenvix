//C clk=2
module l2(input clk, input [15:0] i, input d, output logic [7:0] w);
 always_ff @(posedge clk) if (i >= 16'h100 && i < 16'h108) w[i - 16'h100] <= d;
endmodule
