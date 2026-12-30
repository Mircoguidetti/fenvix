// gen 2'
module t170(input clk, input [3:0][7:0] d, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; for (genvar i = 0; i < 4; i++) always_ff @(posedge clk) m[2'(i)] <= d[i]; endmodule
// gen W'
module t171(input clk, input [3:0][7:0] d, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; for (genvar i = 0; i < 4; i++) always_ff @(posedge clk) m[W'(i)] <= d[i]; endmodule
// gen t_t'
module t172(input clk, input [3:0][7:0] d, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; for (genvar i = 0; i < 4; i++) always_ff @(posedge clk) m[t_t'(i)] <= d[i]; endmodule
// loop 2'
module t173(input clk, input [3:0][7:0] d, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; always_ff @(posedge clk) for (int i = 0; i < 4; i++) m[2'(i)] <= d[i]; endmodule
// loop W'
module t174(input clk, input [3:0][7:0] d, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; always_ff @(posedge clk) for (int i = 0; i < 4; i++) m[W'(i)] <= d[i]; endmodule
// loop t_t'
module t175(input clk, input [3:0][7:0] d, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; always_ff @(posedge clk) for (int i = 0; i < 4; i++) m[t_t'(i)] <= d[i]; endmodule
// loopc 2'
module t176(input [3:0][7:0] d, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; always_comb for (int i = 0; i < 4; i++) m[2'(i)] = d[i]; endmodule
// loopc W'
module t177(input [3:0][7:0] d, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; always_comb for (int i = 0; i < 4; i++) m[W'(i)] = d[i]; endmodule
// loopc t_t'
module t178(input [3:0][7:0] d, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; always_comb for (int i = 0; i < 4; i++) m[t_t'(i)] = d[i]; endmodule
// loopb 2'
module t179(input clk, input [3:0] d, output logic [3:0] o); localparam W = 2; typedef logic [1:0] t_t; always_ff @(posedge clk) for (int i = 0; i < 4; i++) o[2'(i)] <= d[i]; endmodule
// loopb W'
module t180(input clk, input [3:0] d, output logic [3:0] o); localparam W = 2; typedef logic [1:0] t_t; always_ff @(posedge clk) for (int i = 0; i < 4; i++) o[W'(i)] <= d[i]; endmodule
// loopb t_t'
module t181(input clk, input [3:0] d, output logic [3:0] o); localparam W = 2; typedef logic [1:0] t_t; always_ff @(posedge clk) for (int i = 0; i < 4; i++) o[t_t'(i)] <= d[i]; endmodule
// loopu 2'
module t182(input clk, input [3:0][7:0] d, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; always_ff @(posedge clk) for (int unsigned i = 0; i < 4; i++) m[2'(i)] <= d[i]; endmodule
// loopu W'
module t183(input clk, input [3:0][7:0] d, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; always_ff @(posedge clk) for (int unsigned i = 0; i < 4; i++) m[W'(i)] <= d[i]; endmodule
// loopu t_t'
module t184(input clk, input [3:0][7:0] d, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; always_ff @(posedge clk) for (int unsigned i = 0; i < 4; i++) m[t_t'(i)] <= d[i]; endmodule
// genbig 4'
module t185(input clk, input [7:0][7:0] d, output logic [31:0] o); localparam W = 4; typedef logic [3:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; for (genvar i = 0; i < 8; i++) always_ff @(posedge clk) if (d[0][0]) m[4'(i)] <= d[i]; endmodule
// genbig W'
module t186(input clk, input [7:0][7:0] d, output logic [31:0] o); localparam W = 4; typedef logic [3:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; for (genvar i = 0; i < 8; i++) always_ff @(posedge clk) if (d[0][0]) m[W'(i)] <= d[i]; endmodule
// genbig t_t'
module t187(input clk, input [7:0][7:0] d, output logic [31:0] o); localparam W = 4; typedef logic [3:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; for (genvar i = 0; i < 8; i++) always_ff @(posedge clk) if (d[0][0]) m[t_t'(i)] <= d[i]; endmodule
// loopbig 4'
module t188(input clk, input [7:0][7:0] d, output logic [31:0] o); localparam W = 4; typedef logic [3:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; always_ff @(posedge clk) for (int i = 0; i < 8; i++) m[4'(i)] <= d[i]; endmodule
// loopbig W'
module t189(input clk, input [7:0][7:0] d, output logic [31:0] o); localparam W = 4; typedef logic [3:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; always_ff @(posedge clk) for (int i = 0; i < 8; i++) m[W'(i)] <= d[i]; endmodule
// loopbig t_t'
module t190(input clk, input [7:0][7:0] d, output logic [31:0] o); localparam W = 4; typedef logic [3:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; always_ff @(posedge clk) for (int i = 0; i < 8; i++) m[t_t'(i)] <= d[i]; endmodule
// addc 2'
module t191(input clk, input [7:0] d, input [1:0] n, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; always_ff @(posedge clk) m[2'(n + 1)] <= d; endmodule
// addc W'
module t192(input clk, input [7:0] d, input [1:0] n, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; always_ff @(posedge clk) m[W'(n + 1)] <= d; endmodule
// addc t_t'
module t193(input clk, input [7:0] d, input [1:0] n, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; always_ff @(posedge clk) m[t_t'(n + 1)] <= d; endmodule
// intv 2'
module t194(input clk, input [7:0] d, input int n, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; always_ff @(posedge clk) m[2'(n)] <= d; endmodule
// intv W'
module t195(input clk, input [7:0] d, input int n, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; always_ff @(posedge clk) m[W'(n)] <= d; endmodule
// intv t_t'
module t196(input clk, input [7:0] d, input int n, output logic [31:0] o); localparam W = 2; typedef logic [1:0] t_t; logic [7:0] m [4]; assign o = {m[3],m[2],m[1],m[0]}; always_ff @(posedge clk) m[t_t'(n)] <= d; endmodule
