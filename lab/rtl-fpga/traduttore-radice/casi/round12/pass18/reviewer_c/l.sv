//--- af1
module t(input clk, input [3:0] a, b, output logic [3:0] y); logic [3:0] n [2], w [2]; always_comb begin n[0] = a; w = n; y = w[1]; end assign n[1] = b; endmodule
//--- af2
module t(input clk, input [3:0] a, b, output logic y); logic [3:0] n [2]; always_comb begin n[0] = a; y = b[3:0] inside {n}; end assign n[1] = b ^ 3; endmodule
//--- af3
module t(input clk, input [3:0] a, b, output logic [3:0] y); logic [3:0] n [2], w [2]; always_comb begin n[0] = a; w = n; y = w[1] ^ w[0]; end always_comb n[1] = b + a; endmodule
//--- af4
module t(input clk, input [3:0] a, b, output logic [3:0] y); logic [3:0] n [2]; always_comb begin n[0] = a; y = n[1]; end assign n[1] = b; endmodule
//--- af5
module t(input clk, input [3:0] a, b, output logic [3:0] y); logic [3:0] n [2], w [2]; always_comb begin w = n; n[0] = a; y = w[1]; end assign n[1] = b; endmodule
//--- af6
module t(input clk, input [3:0] a, b, input i, output logic [3:0] y, z); logic [3:0] n [2], w [2]; always_comb begin n[0] = a; w = n; end assign n[1] = b; assign y = w[i]; always_ff @(posedge clk) z <= w[1]; endmodule
//--- af7
module t(input clk, input [3:0] a, b, output logic [3:0] y); logic [3:0] n [3], w [3]; always_comb begin n[0] = a; n[2] = n[1] + 1; end assign n[1] = b; always_comb begin w = n; y = w[2]; end endmodule
//--- af8
module t(input clk, input [3:0] a, b, output logic [3:0] y); logic [3:0] n [2]; logic [3:0] w [2]; always_ff @(posedge clk) begin n[0] = a; w = n; y <= w[1]; end always_ff @(posedge clk) n[1] <= b; endmodule
//--- af9
module t(input clk, input [3:0] a, b, output logic [3:0] y); logic [3:0] n [2], w [2]; always_ff @(posedge clk) begin w = n; n[0] = a; y <= w[0] + w[1]; end assign n[1] = b; endmodule
//--- afa
module t(input clk, input e, input [3:0] a, b, output logic [3:0] y, z); logic [3:0] n [2], w [2]; always_comb begin if (e) n = '{a, b}; else begin n[0] = b; n[1] = a; end w = n; y = w[0]; n[1] = 0; end assign z = w[1]; endmodule
//--- pul1
module t(input clk, input [3:0] a, output logic [3:0] y); logic s [2]; always_ff @(posedge clk) begin s = '{0, a[0]}; s[1] = 0; end always_ff @(posedge s[1]) y <= y + 1; endmodule
//--- pul2
module t(input clk, input [3:0] a, output logic [3:0] y); logic s [2]; always_ff @(posedge clk) begin s[1] = a[0]; s = '{0, 0}; end always_ff @(posedge s[1]) y <= y + 1; endmodule
//--- pul3
module t(input clk, input [3:0] a, output logic [3:0] y); typedef struct packed {logic p; logic q;} s_t; s_t s; always_ff @(posedge clk) begin s.p = a[0]; s = '0; end always_ff @(posedge s.p) y <= y + 1; endmodule
//--- pul4
module t(input clk, input [3:0] a, output logic [3:0] y); logic s, p; always_ff @(posedge clk) begin s = a[0]; p = a[1]; s = 0; end wire w = s; always_ff @(posedge w) y <= y + 1; endmodule
//--- pul5
module t(input clk, input [3:0] a, output logic [3:0] y); logic s; task pulse; s = 1; s = 0; endtask always @(posedge clk) begin if (a[0]) pulse; end always_ff @(posedge s) y <= y + 1; endmodule
