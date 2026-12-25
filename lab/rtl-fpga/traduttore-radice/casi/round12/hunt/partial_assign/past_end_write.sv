module past_end_write(input clk, input [3:0] i, input [4:0] d, output logic [9:0] q);
  always_ff @(posedge clk) q[i +: 5] <= d;
endmodule
