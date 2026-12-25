module ll_task(input clk, input [99:0] x, output logic [7:0] a, b);
  task step(input int i); if (x[i]) a <= b ^ 8'(i); b <= b + a; endtask
  always_ff @(posedge clk) for (int i = 0; i < 100; i++) step(i);
endmodule
