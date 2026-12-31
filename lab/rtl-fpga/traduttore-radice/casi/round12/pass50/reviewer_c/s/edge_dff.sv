
module edge_dff (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] p, n; always_ff @(posedge clk) p <= d ^ n; always_ff @(negedge clk) n <= e ^ p; assign y = p ^ n;
endmodule
