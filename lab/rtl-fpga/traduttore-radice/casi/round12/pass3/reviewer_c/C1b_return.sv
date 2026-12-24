module C1b_return(input clk, input rst, en, clr, input [7:0] d, output logic [7:0] y);
  logic [7:0] q [0:1];
  task automatic go;
    if (!en) return;
    if (clr) begin q[0] <= 0; q[1] <= 0; return; end
    q[0] <= d; q[1] <= q[0];
  endtask
  always_ff @(posedge clk) go();
  assign y = q[1];
endmodule
