//--- k1
module t(input clk, input [7:0] d, input [1:0] i, output logic y, z); logic [7:0] m [4]; always_ff @(posedge clk) begin m[i] <= d; y <= d inside {m}; end assign z = d inside {m, 8'h11}; endmodule
//--- k2
module t(input clk, input [7:0] d, input [1:0] i, output logic y, z); logic [7:0] m [4]; always_ff @(posedge clk) begin m[i] = d; y <= 8'h5 inside {m}; end assign z = 0; endmodule
//--- k3
module t(input clk, input [7:0] d, input [1:0] i, output logic y, z); logic [7:0] m [2][2]; always_ff @(posedge clk) begin m[i[0]][i[1]] <= d; end assign z = d inside {m}; assign y = d inside {m[i[0]]}; endmodule
//--- k4
module t(input [7:0] d, output logic y, z); localparam logic [7:0] L [3] = '{8'h1, 8'h80, 8'hff}; assign y = d inside {L}; assign z = !(d inside {L, [8'h20:8'h2f]}); endmodule
//--- k5
module t(input signed [3:0] d, output logic y, z); localparam logic [7:0] L [3] = '{8'h1, 8'h0f, 8'hf0}; assign y = d inside {L}; assign z = 0; endmodule
//--- k6
module t(input [7:0] d, output logic y, z); localparam logic [3:0] L [3] = '{4'h1, 4'h5, 4'hf}; assign y = d inside {L}; assign z = 0; endmodule
//--- k7
module t(input signed [7:0] d, output logic y, z); localparam logic signed [3:0] L [3] = '{-4'sd1, 4'sd5, 4'sd3}; assign y = d inside {L}; assign z = 0; endmodule
//--- k8
module t(input [7:0] d, output logic y, z); localparam int L [3] = '{1, 5, 300}; assign y = d inside {L}; assign z = d inside {5, L}; endmodule
//--- k9
module t(input [7:0] d, output logic y, z); logic [7:0] m [3]; always_comb begin m[0] = d + 1; m[1] = ~d; m[2] = d ^ 8'h3; y = 8'h7 inside {m}; end assign z = (d + 8'd1) inside {m}; endmodule
//--- k10
module t(input [7:0] d, output logic y, z); typedef enum logic [2:0] {A, B, C, D} e; localparam e L [2] = '{B, D}; e s; assign s = e'(d[2:0]); assign y = s inside {L}; assign z = s inside {A, L}; endmodule
//--- k11
module t(input [39:0] d, output logic y, z); localparam logic [39:0] L [2] = '{40'h1, 40'hff00000000}; assign y = d inside {L}; localparam logic [99:0] M [2] = '{100'h1, 100'hff00000000}; assign z = 100'(d) inside {M}; endmodule
//--- k12
module t(input [7:0] d, output logic y, z); localparam logic [7:0] L [3] = '{8'h1, 8'h80, 8'hff}; always_comb case (d) inside L: y = 1; default: y = 0; endcase assign z = 0; endmodule
//--- k13
module t(input [7:0] d, output logic y, z); localparam logic [2:0][7:0] L = {8'h1, 8'h80, 8'hff}; assign y = d inside {L}; assign z = d inside {L[0], L[2]}; endmodule
