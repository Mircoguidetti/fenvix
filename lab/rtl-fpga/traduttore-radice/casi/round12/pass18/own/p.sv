typedef logic [0:2] asc_t; typedef struct packed { asc_t k; logic [2:0] d; } st_t;
module p(input a, b, input signed [7:0] s, output [0:3][1:0] y, output [2:0] d, output asc_t z, output st_t q, output [2:0] w);
 localparam logic [0:7] LUT = '{1,1,0,0,0,1,0,0};
 assign y = '{a, b, 2'd3, {a,b}}; assign d = '{a, b, 1'b0}; assign z = '{a, b, 1'b1}; assign q = '{'{a,b,a}, '{b,b,a}}; assign w = LUT[a] ? {LUT[2:4]} : '{default: b};
endmodule
