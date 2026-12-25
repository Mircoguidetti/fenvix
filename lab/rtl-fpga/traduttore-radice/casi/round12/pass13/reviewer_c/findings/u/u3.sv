module u3(input clk, input [7:0] a, input rst, output logic [7:0] q);
  wire on = 1'b1; wire nrst = ~on; logic [7:0] seed; initial seed = nrst ? 8'd1 : 8'd2;
  always_ff @(posedge clk or posedge rst) if (rst) q <= seed; else q <= q + a;
endmodule
