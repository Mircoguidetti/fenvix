module se_task_comb(input clk, input [7:0] a, b, output logic [7:0] q, r);
  logic [7:0] t;
  task u; t = a & b; r = t | q; endtask
  always_comb begin q = b - a; u; q = q ^ t; end
endmodule
