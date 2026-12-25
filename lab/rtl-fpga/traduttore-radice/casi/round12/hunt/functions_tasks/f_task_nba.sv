module f_task_nba(input clk, input [7:0] a, input c, output logic [7:0] q, r);
  task w(input [7:0] v); q <= v; if (c) r <= q; endtask
  always_ff @(posedge clk) begin w(a); if (a[0]) w(~a); end
endmodule
