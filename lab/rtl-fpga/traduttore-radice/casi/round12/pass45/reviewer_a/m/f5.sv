// early 8'
module t100(input logic [3:0][7:0] v, output logic [15:0] o); localparam W = 8; typedef logic [7:0] t_t; assign o = 8'(v >> 4) + 16'd0; endmodule
// early W'
module t101(input logic [3:0][7:0] v, output logic [15:0] o); localparam W = 8; typedef logic [7:0] t_t; assign o = W'(v >> 4) + 16'd0; endmodule
// early t_t'
module t102(input logic [3:0][7:0] v, output logic [15:0] o); localparam W = 8; typedef logic [7:0] t_t; assign o = t_t'(v >> 4) + 16'd0; endmodule
// forg 40'
module t103(input logic signed [3:0][7:0] v, output logic [39:0] o, output logic [7:0] p); localparam W = 40; typedef logic [39:0] t_t; assign p = v[1]; assign o = 40'(v); endmodule
// forg W'
module t104(input logic signed [3:0][7:0] v, output logic [39:0] o, output logic [7:0] p); localparam W = 40; typedef logic [39:0] t_t; assign p = v[1]; assign o = W'(v); endmodule
// forg t_t'
module t105(input logic signed [3:0][7:0] v, output logic [39:0] o, output logic [7:0] p); localparam W = 40; typedef logic [39:0] t_t; assign p = v[1]; assign o = t_t'(v); endmodule
// again 16'
module t106(input logic signed [7:0] v, input [15:0] u, output logic [15:0] o); localparam W = 16; typedef logic [15:0] t_t; assign o = u + 16'(v >>> 2); endmodule
// again W'
module t107(input logic signed [7:0] v, input [15:0] u, output logic [15:0] o); localparam W = 16; typedef logic [15:0] t_t; assign o = u + W'(v >>> 2); endmodule
// again t_t'
module t108(input logic signed [7:0] v, input [15:0] u, output logic [15:0] o); localparam W = 16; typedef logic [15:0] t_t; assign o = u + t_t'(v >>> 2); endmodule
// againd 16'
module t109(input logic signed [7:0] v, input [15:0] u, output logic [15:0] o); localparam W = 16; typedef logic [15:0] t_t; assign o = u ^ 16'(v / 3); endmodule
// againd W'
module t110(input logic signed [7:0] v, input [15:0] u, output logic [15:0] o); localparam W = 16; typedef logic [15:0] t_t; assign o = u ^ W'(v / 3); endmodule
// againd t_t'
module t111(input logic signed [7:0] v, input [15:0] u, output logic [15:0] o); localparam W = 16; typedef logic [15:0] t_t; assign o = u ^ t_t'(v / 3); endmodule
// one 1'
module t112(input logic [7:0] v, output logic [7:0] o); localparam W = 1; typedef logic [0:0] t_t; assign o = v + 1'('1); endmodule
// one W'
module t113(input logic [7:0] v, output logic [7:0] o); localparam W = 1; typedef logic [0:0] t_t; assign o = v + W'('1); endmodule
// one t_t'
module t114(input logic [7:0] v, output logic [7:0] o); localparam W = 1; typedef logic [0:0] t_t; assign o = v + t_t'('1); endmodule
// idx2 3'
module t115(input clk, input [5:0] n, input [7:0] d, output logic [31:0] o); localparam W = 3; typedef logic [2:0] t_t; logic [3:0][7:0] m; always_ff @(posedge clk) m[3'(n)] <= d; assign o = m; endmodule
// idx2 W'
module t116(input clk, input [5:0] n, input [7:0] d, output logic [31:0] o); localparam W = 3; typedef logic [2:0] t_t; logic [3:0][7:0] m; always_ff @(posedge clk) m[W'(n)] <= d; assign o = m; endmodule
// idx2 t_t'
module t117(input clk, input [5:0] n, input [7:0] d, output logic [31:0] o); localparam W = 3; typedef logic [2:0] t_t; logic [3:0][7:0] m; always_ff @(posedge clk) m[t_t'(n)] <= d; assign o = m; endmodule
// idxf 3'
module t118(input clk, input [5:0] n, input d, output logic [31:0] o); localparam W = 3; typedef logic [2:0] t_t; struct packed {logic v; logic [6:0] p;} m [4]; always_ff @(posedge clk) m[3'(n)].v <= d; assign o = {m[3],m[2],m[1],m[0]}; endmodule
// idxf W'
module t119(input clk, input [5:0] n, input d, output logic [31:0] o); localparam W = 3; typedef logic [2:0] t_t; struct packed {logic v; logic [6:0] p;} m [4]; always_ff @(posedge clk) m[W'(n)].v <= d; assign o = {m[3],m[2],m[1],m[0]}; endmodule
// idxf t_t'
module t120(input clk, input [5:0] n, input d, output logic [31:0] o); localparam W = 3; typedef logic [2:0] t_t; struct packed {logic v; logic [6:0] p;} m [4]; always_ff @(posedge clk) m[t_t'(n)].v <= d; assign o = {m[3],m[2],m[1],m[0]}; endmodule
// idxs 4'
module t121(input clk, input [5:0] n, input [3:0] d, output logic [31:0] o); localparam W = 4; typedef logic [3:0] t_t; always_ff @(posedge clk) o[4'(n)*4 +: 4] <= d; endmodule
// idxs W'
module t122(input clk, input [5:0] n, input [3:0] d, output logic [31:0] o); localparam W = 4; typedef logic [3:0] t_t; always_ff @(posedge clk) o[W'(n)*4 +: 4] <= d; endmodule
// idxs t_t'
module t123(input clk, input [5:0] n, input [3:0] d, output logic [31:0] o); localparam W = 4; typedef logic [3:0] t_t; always_ff @(posedge clk) o[t_t'(n)*4 +: 4] <= d; endmodule
// neg 2'
module t124(input clk, input signed [3:0] n, input [7:0] d, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; always_ff @(posedge clk) m[2'(n)] <= d; assign o = {m[3],m[2],m[1],m[0]}; endmodule
// neg W'
module t125(input clk, input signed [3:0] n, input [7:0] d, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; always_ff @(posedge clk) m[W'(n)] <= d; assign o = {m[3],m[2],m[1],m[0]}; endmodule
// neg t_t'
module t126(input clk, input signed [3:0] n, input [7:0] d, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; always_ff @(posedge clk) m[t_t'(n)] <= d; assign o = {m[3],m[2],m[1],m[0]}; endmodule
// neg1 2'
module t127(input clk, input signed [3:0] n, input [7:0] d, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; always_ff @(posedge clk) m[2'(n + 1)] <= d; assign o = {m[3],m[2],m[1],m[0]}; endmodule
// neg1 W'
module t128(input clk, input signed [3:0] n, input [7:0] d, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; always_ff @(posedge clk) m[W'(n + 1)] <= d; assign o = {m[3],m[2],m[1],m[0]}; endmodule
// neg1 t_t'
module t129(input clk, input signed [3:0] n, input [7:0] d, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; always_ff @(posedge clk) m[t_t'(n + 1)] <= d; assign o = {m[3],m[2],m[1],m[0]}; endmodule
// negx 2'
module t130(input clk, input signed [3:0] n, k, input [7:0] d, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; always_ff @(posedge clk) m[2'(n ^ k)] <= d; assign o = {m[3],m[2],m[1],m[0]}; endmodule
// negx W'
module t131(input clk, input signed [3:0] n, k, input [7:0] d, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; always_ff @(posedge clk) m[W'(n ^ k)] <= d; assign o = {m[3],m[2],m[1],m[0]}; endmodule
// negx t_t'
module t132(input clk, input signed [3:0] n, k, input [7:0] d, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; always_ff @(posedge clk) m[t_t'(n ^ k)] <= d; assign o = {m[3],m[2],m[1],m[0]}; endmodule
