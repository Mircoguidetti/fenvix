//C top clk=2
module top(input clk, rst_n, input [7:0] a, b, input [2:0] s, t, input e, w, output logic [7:0] y, output logic [31:0] z);
typedef enum logic [1:0] {A, B, C} e_t; e_t q; assign q = e_t'(s[1:0]); assign y = q.num(); assign z = q inside {A, C};
endmodule
