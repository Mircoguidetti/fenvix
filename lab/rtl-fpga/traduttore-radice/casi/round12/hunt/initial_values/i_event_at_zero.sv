module i_event_at_zero(input clk, rst_n, input [3:0] d, output logic [3:0] q); wire r = ~rst_n; always_ff @(posedge clk or posedge r) if (r) q <= 4'd9; else q <= q + d; endmodule
