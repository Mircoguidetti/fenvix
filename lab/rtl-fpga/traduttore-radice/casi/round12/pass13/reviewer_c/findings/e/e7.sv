module e7(input clk, input [2:0] a, output logic [2:0] y, output logic [3:0] n);
  logic r = 1; initial #0 r = 0;
  always_ff @(posedge clk) y <= a; initial n <= 4'd1; always_ff @(posedge clk) n <= {n[2:0], n[3]};
endmodule
