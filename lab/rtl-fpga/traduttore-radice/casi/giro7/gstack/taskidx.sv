module taskidx(input logic clk, input logic [2:0] i, input logic [2:0] d, output logic [7:0] q);
  task wr(input logic [2:0] k, input logic x); q[k] <= x; endtask
  always_ff @(posedge clk) wr(i, d[0]);
endmodule
