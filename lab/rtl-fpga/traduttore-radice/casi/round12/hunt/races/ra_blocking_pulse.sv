module ra_blocking_pulse(input clk, input [7:0] a, output logic [7:0] r); logic p; always @(posedge clk) begin p = 1; p = a[0]; p = 0; end always @(posedge p) r <= r + 1; endmodule
