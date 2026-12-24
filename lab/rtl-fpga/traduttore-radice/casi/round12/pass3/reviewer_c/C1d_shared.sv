module C1d_shared(input clk, input a, b, i, input [7:0] d, output logic [7:0] y0, y1, output logic busy);
  logic [7:0] q [0:1];
  task automatic go;
    if (a) begin
      q[0] <= 8'd1; q[1] <= 8'd2;
      if (b) begin q[i] <= d; return; end
    end else q[0] <= 8'd9;
    busy <= ~busy;
  endtask
  always_ff @(posedge clk) go();
  assign y0 = q[0]; assign y1 = q[1];
endmodule
