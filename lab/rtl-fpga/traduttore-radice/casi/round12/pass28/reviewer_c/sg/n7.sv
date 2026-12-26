





module n7(input clk, input signed [2:0] p, input [7:0] d, output logic [63:0] o); typedef struct packed {logic [3:0] a, b;} s; s [7:0] m; always_ff @(posedge clk) m[p].a <= d; assign o = m; endmodule
