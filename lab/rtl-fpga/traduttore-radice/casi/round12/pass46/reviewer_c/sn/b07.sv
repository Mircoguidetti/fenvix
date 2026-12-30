module b07(input clk, rst_n, input [7:0] d, output logic [7:0] q, p); // two always for the same struct with different fields
struct packed { logic [7:0] a, b; } r; always_ff @(posedge clk or negedge rst_n) if (!rst_n) r.a <= 0; else r.a <= d; always_ff @(posedge clk) r.b <= r.a; assign q = r.b, p = r.a; endmodule
