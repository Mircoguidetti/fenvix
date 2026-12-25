module t_1a(input clk, input rst_n, input signed [11:0] s, output logic [2:0] cls); logic signed [11:0] pre; always_ff @(posedge clk) pre <= s; always_ff @(posedge clk or negedge rst_n) if (!rst_n) cls <= 0; else case (s - pre) inside [-2048:-100]: cls <= 1; [-99:-1]: cls <= 2; 12'd0: cls <= 3; [1:99]: cls <= 4; default: cls <= 5; endcase endmodule
module t_1b(input clk, input signed [7:0] a, output logic z); always_comb case (-a) inside [-10:-1]: z = 1; 8'd20: z = 1; default: z = 0; endcase endmodule
module t_1c(input clk, input signed [7:0] a, output logic z); typedef struct packed {logic signed [7:0] v;} S; S s; assign s.v = a; always_comb case (s.v) inside [-10:-1]: z = 1; 8'd20: z = 1; default: z = 0; endcase endmodule
module t_1d(input clk, input signed [7:0] a, output logic z); logic signed [7:0] m [2]; always_comb begin m[0] = a; m[1] = ~a; end always_comb case (m[0]) inside [-10:-1]: z = 1; 8'd20: z = 1; default: z = 0; endcase endmodule
module t_1e(input clk, input signed [7:0] a, output logic z); always_comb case ($signed(a[6:0])) inside [-10:-1]: z = 1; 8'd20: z = 1; default: z = 0; endcase endmodule
module t_1f(input clk, input signed [7:0] a, output logic z); function automatic signed [7:0] f(input signed [7:0] x); return x + 1; endfunction always_comb case (f(a)) inside [-10:-1]: z = 1; 8'd20: z = 1; default: z = 0; endcase endmodule
module t_1g(input clk, input signed [7:0] a, output logic z); always_comb case (int'(a)) inside [-10:-1]: z = 1; 8'd20: z = 1; default: z = 0; endcase endmodule
module t_1h(input clk, input signed [7:0] a, b, output logic z); assign z = (a - b) inside {[-10:-1], 8'd200}; endmodule
module t_1i(input clk, input signed [7:0] a, b, output logic z); assign z = (a > b ? a : b) inside {8'hf0, [0:3]}; endmodule
