module l3(input clk, input [3:0] a, output logic [3:0] z, output logic [3:0] q);
  logic [3:0] o;
  assign z = o + 4'd1;
  task t(input [3:0] x); /* verilator no_inline_task */ o = x ^ 4'd5; endtask
  always_ff @(posedge clk) t(a);
  always_ff @(posedge clk) q <= z;
endmodule
