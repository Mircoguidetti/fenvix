//C clk=2
module l1(input clk, input signed [15:0] i, input d, output logic [7:0] w);
 always_ff @(posedge clk) if (i >= 0 && i < 8) w[i] <= d;
endmodule
