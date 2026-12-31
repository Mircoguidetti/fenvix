//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
typedef struct packed { logic [7:0] d; logic v; } u; u r; assign r.d = a; always_ff @(posedge clk) r.v <= e; assign y = r.d; assign z = r.v;
endmodule
