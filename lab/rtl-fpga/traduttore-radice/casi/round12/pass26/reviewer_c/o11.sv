module o11(input clk, input [7:0] a, b, output logic [7:0] q, r, s);
typedef enum logic [2:0] {A=1, B, C=5, D} e; e x; always_ff @(posedge clk) if (!$cast(x, a[2:0])) x <= A; assign q = x.num(); assign r = x inside {B, [C:D]}; assign s = x == x.first();
endmodule
