module t(input clk, input [7:0] c, input [3:0] d, output logic [3:0] y [0:3], output [3:0] o0);
 typedef struct packed { logic signed [2:0] i; logic [4:0] r; } f_t; f_t [1:0] f; logic [3:0] m [0:3];
 always_ff @(posedge clk) begin f <= {f[0], c}; if (f[1].i >= 0) m[f[1].i] <= d; end assign y = m; assign o0 = m[0];
endmodule
