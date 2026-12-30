// plus 3'
module t140(input clk, input [5:0] n, input [7:0] d, output logic [31:0] o); localparam W = 3; typedef logic [2:0] t_t; always_ff @(posedge clk) o[3'(n)*8 +: 8] <= d; endmodule
// plus W'
module t141(input clk, input [5:0] n, input [7:0] d, output logic [31:0] o); localparam W = 3; typedef logic [2:0] t_t; always_ff @(posedge clk) o[W'(n)*8 +: 8] <= d; endmodule
// plus t_t'
module t142(input clk, input [5:0] n, input [7:0] d, output logic [31:0] o); localparam W = 3; typedef logic [2:0] t_t; always_ff @(posedge clk) o[t_t'(n)*8 +: 8] <= d; endmodule
// plus $bits(t_t)'
module t143(input clk, input [5:0] n, input [7:0] d, output logic [31:0] o); localparam W = 3; typedef logic [2:0] t_t; always_ff @(posedge clk) o[$bits(t_t)'(n)*8 +: 8] <= d; endmodule
// sum1 4'
module t144(input clk, input [5:0] n, input d, output logic [7:0] o); localparam W = 4; typedef logic [3:0] t_t; always_ff @(posedge clk) o[4'(n + 6'd1)] <= d; endmodule
// sum1 W'
module t145(input clk, input [5:0] n, input d, output logic [7:0] o); localparam W = 4; typedef logic [3:0] t_t; always_ff @(posedge clk) o[W'(n + 6'd1)] <= d; endmodule
// sum1 t_t'
module t146(input clk, input [5:0] n, input d, output logic [7:0] o); localparam W = 4; typedef logic [3:0] t_t; always_ff @(posedge clk) o[t_t'(n + 6'd1)] <= d; endmodule
// sum1 $bits(t_t)'
module t147(input clk, input [5:0] n, input d, output logic [7:0] o); localparam W = 4; typedef logic [3:0] t_t; always_ff @(posedge clk) o[$bits(t_t)'(n + 6'd1)] <= d; endmodule
// md 3'
module t148(input clk, input [5:0] n, input a, input [7:0] d, output logic [63:0] o); localparam W = 3; typedef logic [2:0] t_t; logic [7:0] m [2][4]; always_ff @(posedge clk) m[a][3'(n)] <= d; always_comb for (int i = 0; i < 8; i++) o[i*8 +: 8] = m[i/4][i%4]; endmodule
// md W'
module t149(input clk, input [5:0] n, input a, input [7:0] d, output logic [63:0] o); localparam W = 3; typedef logic [2:0] t_t; logic [7:0] m [2][4]; always_ff @(posedge clk) m[a][W'(n)] <= d; always_comb for (int i = 0; i < 8; i++) o[i*8 +: 8] = m[i/4][i%4]; endmodule
// md t_t'
module t150(input clk, input [5:0] n, input a, input [7:0] d, output logic [63:0] o); localparam W = 3; typedef logic [2:0] t_t; logic [7:0] m [2][4]; always_ff @(posedge clk) m[a][t_t'(n)] <= d; always_comb for (int i = 0; i < 8; i++) o[i*8 +: 8] = m[i/4][i%4]; endmodule
// md $bits(t_t)'
module t151(input clk, input [5:0] n, input a, input [7:0] d, output logic [63:0] o); localparam W = 3; typedef logic [2:0] t_t; logic [7:0] m [2][4]; always_ff @(posedge clk) m[a][$bits(t_t)'(n)] <= d; always_comb for (int i = 0; i < 8; i++) o[i*8 +: 8] = m[i/4][i%4]; endmodule
// comb 4'
module t152(input [5:0] n, input d, output logic [7:0] o); localparam W = 4; typedef logic [3:0] t_t; always_comb begin o = 0; o[4'(n)] = d; end endmodule
// comb W'
module t153(input [5:0] n, input d, output logic [7:0] o); localparam W = 4; typedef logic [3:0] t_t; always_comb begin o = 0; o[W'(n)] = d; end endmodule
// comb t_t'
module t154(input [5:0] n, input d, output logic [7:0] o); localparam W = 4; typedef logic [3:0] t_t; always_comb begin o = 0; o[t_t'(n)] = d; end endmodule
// comb $bits(t_t)'
module t155(input [5:0] n, input d, output logic [7:0] o); localparam W = 4; typedef logic [3:0] t_t; always_comb begin o = 0; o[$bits(t_t)'(n)] = d; end endmodule
// fifo 3'
module t156(input clk, input [5:0] n, input [7:0] d, output logic [7:0] o); localparam W = 3; typedef logic [2:0] t_t; logic [7:0] mem [4]; logic [3:0] wp; always_ff @(posedge clk) begin wp <= wp + 1; mem[3'(wp)] <= d; end assign o = mem[n[1:0]]; endmodule
// fifo W'
module t157(input clk, input [5:0] n, input [7:0] d, output logic [7:0] o); localparam W = 3; typedef logic [2:0] t_t; logic [7:0] mem [4]; logic [3:0] wp; always_ff @(posedge clk) begin wp <= wp + 1; mem[W'(wp)] <= d; end assign o = mem[n[1:0]]; endmodule
// fifo t_t'
module t158(input clk, input [5:0] n, input [7:0] d, output logic [7:0] o); localparam W = 3; typedef logic [2:0] t_t; logic [7:0] mem [4]; logic [3:0] wp; always_ff @(posedge clk) begin wp <= wp + 1; mem[t_t'(wp)] <= d; end assign o = mem[n[1:0]]; endmodule
// fifo $bits(t_t)'
module t159(input clk, input [5:0] n, input [7:0] d, output logic [7:0] o); localparam W = 3; typedef logic [2:0] t_t; logic [7:0] mem [4]; logic [3:0] wp; always_ff @(posedge clk) begin wp <= wp + 1; mem[$bits(t_t)'(wp)] <= d; end assign o = mem[n[1:0]]; endmodule
// sub 3'
module t160(input clk, input [5:0] n, input [7:0] d, output logic [7:0] o); localparam W = 3; typedef logic [2:0] t_t; logic [7:0] mem [4]; always_ff @(posedge clk) mem[3'(n >> 1)] <= d; assign o = mem[n[1:0]]; endmodule
// sub W'
module t161(input clk, input [5:0] n, input [7:0] d, output logic [7:0] o); localparam W = 3; typedef logic [2:0] t_t; logic [7:0] mem [4]; always_ff @(posedge clk) mem[W'(n >> 1)] <= d; assign o = mem[n[1:0]]; endmodule
// sub t_t'
module t162(input clk, input [5:0] n, input [7:0] d, output logic [7:0] o); localparam W = 3; typedef logic [2:0] t_t; logic [7:0] mem [4]; always_ff @(posedge clk) mem[t_t'(n >> 1)] <= d; assign o = mem[n[1:0]]; endmodule
// sub $bits(t_t)'
module t163(input clk, input [5:0] n, input [7:0] d, output logic [7:0] o); localparam W = 3; typedef logic [2:0] t_t; logic [7:0] mem [4]; always_ff @(posedge clk) mem[$bits(t_t)'(n >> 1)] <= d; assign o = mem[n[1:0]]; endmodule
// guard 3'
module t164(input clk, input [5:0] n, input [7:0] d, output logic [7:0] o); localparam W = 3; typedef logic [2:0] t_t; logic [7:0] mem [4]; always_ff @(posedge clk) if (n < 4) mem[3'(n)] <= d; assign o = mem[n[1:0]]; endmodule
// guard W'
module t165(input clk, input [5:0] n, input [7:0] d, output logic [7:0] o); localparam W = 3; typedef logic [2:0] t_t; logic [7:0] mem [4]; always_ff @(posedge clk) if (n < 4) mem[W'(n)] <= d; assign o = mem[n[1:0]]; endmodule
// guard t_t'
module t166(input clk, input [5:0] n, input [7:0] d, output logic [7:0] o); localparam W = 3; typedef logic [2:0] t_t; logic [7:0] mem [4]; always_ff @(posedge clk) if (n < 4) mem[t_t'(n)] <= d; assign o = mem[n[1:0]]; endmodule
// guard $bits(t_t)'
module t167(input clk, input [5:0] n, input [7:0] d, output logic [7:0] o); localparam W = 3; typedef logic [2:0] t_t; logic [7:0] mem [4]; always_ff @(posedge clk) if (n < 4) mem[$bits(t_t)'(n)] <= d; assign o = mem[n[1:0]]; endmodule
