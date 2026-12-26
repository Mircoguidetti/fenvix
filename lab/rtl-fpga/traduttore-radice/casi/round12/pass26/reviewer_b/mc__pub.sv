//C clk=2
module pub(input clk, input [7:0] a, output [7:0] y); logic [7:0] c /*verilator public*/; logic [7:0] d /*verilator public_flat_rd*/; logic [7:0] e /*verilator public_flat_rw @(posedge clk)*/; always_ff @(posedge clk) begin c <= a; d <= c; end always_ff @(posedge clk) e <= d; assign y = e; endmodule
