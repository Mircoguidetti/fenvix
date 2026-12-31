//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
typedef enum logic [1:0] {A, B, C} e_t; e_t q; always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= A; else if (e) q <= q.next(); assign y = q; assign z = q == q.last();
endmodule
