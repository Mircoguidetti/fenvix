package p56; typedef logic signed [2:0] t0_t; localparam int NOTHING56 = 0; endpackage
module t56(input logic [15:0] s, input logic  c, output logic g, output h); import p56::*; localparam logic [7:0] C1 = 8'h8c; wire [39:0] o; wire m; k56 #(.P(p56::t0_t'(1) - C1)) k(o, m);  wire [39:0] e = 16'hff75; assign g = o != e || m != 1'b0; assign h = 0; endmodule
module k56 #(parameter logic [15:0] P = 32'd3)(output [39:0] o, output m); assign o = P; assign m = P * 0 - 1 < 0; endmodule
