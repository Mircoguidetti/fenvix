module rf_signed_packed(input clk, input [7:0] a, output logic signed [15:0] q, r, s);
  typedef struct packed signed {logic [3:0] x; logic signed [3:0] y;} p_t; p_t p; logic signed [1:0][3:0] v; assign p = a; assign v = a; assign q = p; assign r = v[1]; assign s = v;
endmodule
