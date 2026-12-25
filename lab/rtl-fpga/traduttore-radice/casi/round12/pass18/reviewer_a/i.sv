module t_q1(input clk, input [1:0] a, b, output reg [7:0] y); always @(posedge clk) begin y = 0; repeat ((a + b) >> 1) y = y + 1; end endmodule
module t_q2(input clk, input [1:0] a, output reg [7:0] y); always @(posedge clk) begin y = 0; repeat (a ** 2) y = y + 1; end endmodule
module t_q3(input clk, input [3:0] a, b, output reg [7:0] y); always @(posedge clk) begin y = 0; repeat ((a + b) >> 2) y = y + 1; end endmodule
module t_q4(input clk, input [3:0] a, b, output reg [7:0] y); always @(posedge clk) begin y = 0; repeat ((a + b) / 4'd3) y = y + 1; end endmodule
module t_q5(input clk, input [3:0] a, b, output reg [7:0] y); always @(posedge clk) begin y = 0; repeat ((a * b) % 4'd5) y = y + 1; end endmodule
module t_q6(input clk, input [2:0] a, output reg [7:0] y); wire [2:0] n = 3'd5; always @(posedge clk) begin y = 0; repeat (n + 3'd4) y = y + a; end endmodule
module t_q7(input clk, input [2:0] a, output reg [7:0] y); integer i; always @(posedge clk) begin y = 0; repeat ((a + 3'd1) ? 2 : 3) y = y + 1; end endmodule
module t_c1(input clk, input signed [7:0] a, b, output logic [1:0] z, ok); always_comb case (a - b) inside [-128:-1]: z = 1; [0:9]: z = 2; 8'd10: z = 3; default: z = 0; endcase
 wire signed [7:0] d = a - b; assign ok = d inside {[-128:-1]} ? 1 : d inside {[0:9]} ? 2 : d == 10 ? 3 : 0; endmodule
module t_c2(input clk, input signed [7:0] a, b, output logic [1:0] z); always_comb case (a >>> 1) inside [-128:-1]: z = 1; [0:9]: z = 2; 8'd10: z = 3; default: z = 0; endcase endmodule
module t_c3(input clk, input signed [7:0] a, b, output logic [1:0] z); always_comb case (a) inside [-8'sd100:-8'sd1]: z = 1; [8'sd0:8'sd9]: z = 2; 8'd10: z = 3; default: z = 0; endcase endmodule
module t_c4(input clk, input signed [7:0] a, b, output logic [1:0] z); always_comb case (a & b) inside [-100:-1]: z = 1; [8'sd0:8'sd9]: z = 2; 8'd10: z = 3; default: z = 0; endcase endmodule
module t_c5(input clk, input signed [7:0] a, b, output logic z); assign z = (a + b) inside {[-100:-1], 8'd200}; endmodule
module t_c6(input clk, input signed [7:0] a, b, output logic z); assign z = (a + b) inside {16'd240, 16'd3}; endmodule
module t_c7(input clk, input signed [7:0] a, b, output logic z); assign z = (b[0] ? a : b) inside {16'd240, 16'd3}; endmodule
module t_c8(input clk, input signed [7:0] a, b, output logic z); assign z = (a) inside {[16'd240:16'd250], 3}; endmodule
module t_c9(input clk, input signed [7:0] a, b, output logic [1:0] z); localparam logic [7:0] T = 10; localparam M = -100; always_comb unique case (a) inside [M:-1]: z = 1; T: z = 3; default: z = 0; endcase endmodule
module t_ca(input clk, input signed [7:0] a, b, output logic [1:0] z); always_comb case (a) inside [-100:-1]: z = 1; b: z = 2; 8'h8?: z = 3; default: z = 0; endcase endmodule
module t_cb(input clk, input signed [7:0] a, b, output logic [1:0] z); always_comb case (a) inside [-100:-1]: z = 1; {b}: z = 2; default: z = 0; endcase endmodule
module t_cc(input clk, input signed [7:0] a, b, output logic [1:0] z); typedef enum logic [7:0] {A = 8'd10, B = 8'd20} E; always_comb case (a) inside [-100:-1]: z = 1; A: z = 2; B: z = 3; default: z = 0; endcase endmodule
module t_cd(input clk, input signed [7:0] a, b, output logic [1:0] z); always_comb case (a) inside [-100:-1]: z = 1; b[3:0]: z = 2; default: z = 0; endcase endmodule
