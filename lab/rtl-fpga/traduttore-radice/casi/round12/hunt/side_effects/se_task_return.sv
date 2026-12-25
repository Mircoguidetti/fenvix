module se_task_return(input clk, input [7:0] a, output logic [7:0] q, r);
  task automatic t; q <= a; if (a[0]) return; r <= q; if (a[1]) return; q <= r; endtask
  always_ff @(posedge clk) begin t; if (a[2]) r <= 5; end
endmodule
