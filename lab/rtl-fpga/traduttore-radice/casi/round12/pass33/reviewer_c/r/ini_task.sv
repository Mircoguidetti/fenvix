module t(input clk, input [7:0] d, output logic [7:0] q, output o);
  logic r; logic [7:0] x; task rst; begin r = 1; x = 8'h7; end endtask initial rst; assign o = r;
  always_ff @(posedge clk) if (r) begin rst; r <= d[0]; q <= x; end else begin q <= q + 1; r <= d[1]; x = d; end
endmodule
