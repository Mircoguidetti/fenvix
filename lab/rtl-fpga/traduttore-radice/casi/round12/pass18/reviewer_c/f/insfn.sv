module t(input clk, input signed [7:0] a, output logic y, z, w, v); localparam signed [7:0] L = -3; typedef enum logic signed [7:0] {P=-1,Q=2} e_t;
 assign y = a inside {P, Q}; assign z = a inside {[L:8'sd4]}; assign w = a inside {-1, 5}; assign v = a inside {8'd255}; endmodule
