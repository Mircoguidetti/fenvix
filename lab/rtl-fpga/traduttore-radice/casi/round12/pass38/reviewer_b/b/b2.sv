typedef struct { logic [3:0] a; logic b; } us_t;
module b2(input clk, input us_t a, output us_t o, output logic [3:0] q);
 always_ff @(posedge clk) q <= a.a; assign o = a;
endmodule
