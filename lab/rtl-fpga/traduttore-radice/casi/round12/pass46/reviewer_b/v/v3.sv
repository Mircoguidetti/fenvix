module mon(input clk, input [7:0] q, output logic [7:0] pk); always_ff @(posedge clk) if (q > pk) pk <= q; endmodule
module core(input clk, input [7:0] d, output logic [7:0] q); logic [7:0] h; always_ff @(posedge clk) begin h <= d; q <= h; end endmodule
module v3(input clk, input [7:0] d, output [7:0] q, p, x); core c(.*); bind core mon mm(.clk(clk), .q(h), .pk()); assign p = c.mm.pk; assign x = c.h; endmodule
