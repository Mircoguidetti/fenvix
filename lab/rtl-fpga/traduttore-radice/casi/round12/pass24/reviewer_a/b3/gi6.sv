module gi6 #(parameter logic signed [7:0] S = -16, parameter logic [15:0] U = 20)(input clk, input [7:0] d, output logic [15:0] o, output e1);
typedef enum logic [7:0] {A = 8'd40 + 8'(S / 2), B = 8'd60 - 8'(S >>> 3)} e_t; e_t q; always_ff @(posedge clk) q <= d[0] ? A : B; assign o = {A, B}; assign e1 = A != 32 || B != 62;
endmodule
