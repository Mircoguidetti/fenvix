//--- w1
module t(input clk, input [7:0] d, b, output logic [7:0] y); logic [255:0] m; logic [7:0] c; always_ff @(posedge clk) begin c = 0; for (int i = 0; i < 100; i++) begin c = c ^ m[7:0]; m <= {d, m[255:8]} + i; end y <= c; end endmodule
//--- w2
module t(input clk, input [7:0] d, b, output logic [7:0] y); typedef struct packed {logic [7:0] a, b;} s; s m; logic [7:0] c; always_ff @(posedge clk) begin c = 0; for (int i = 0; i < 100; i++) begin c = c + m.a; m.a <= d + i; end y <= c; end endmodule
//--- w3
module t(input clk, input [7:0] d, b, output logic [7:0] y); logic [7:0] m [2]; function automatic [7:0] f(input [7:0] k); f = m[k[0]] + k; endfunction logic [7:0] c; always_ff @(posedge clk) begin c = 0; for (int i = 0; i < 100; i++) begin c = c ^ f(i); m[0] <= d + i; end y <= c; end endmodule
//--- w4
module t(input clk, input [7:0] d, b, output logic [7:0] y); logic [7:0] m; wire [7:0] w = m + 1; logic [7:0] c; always_ff @(posedge clk) begin c = 0; for (int i = 0; i < 100; i++) begin c = c ^ w; m <= d + i; end y <= c; end endmodule
//--- w5
module t(input clk, input [7:0] d, b, output logic [7:0] y); logic [7:0] m [2], w [2]; assign w = m; logic [7:0] c, x [2]; always_ff @(posedge clk) begin c = 0; for (int i = 0; i < 100; i++) begin x = w; c = c ^ x[0]; m[0] <= d + i; end y <= c; m[1] <= b; end endmodule
//--- w6
module t(input clk, input [7:0] d, b, output logic [7:0] y); logic [7:0] m; logic [7:0] c; integer i; always @(posedge clk) begin c = 0; i = 0; while (i < 100) begin if (m == i) c = c + 1; m <= d; i = i + 1; end y <= c; end endmodule
//--- w7
module t(input clk, input [7:0] d, b, output logic [7:0] y); logic [7:0] m, n; always @(posedge clk) begin repeat (100) begin n <= m; m <= d; end y <= n; end endmodule
//--- w8
module t(input clk, input [7:0] d, b, output logic [7:0] y); logic [7:0] m, n; task tk; begin n <= m; m <= d; end endtask always @(posedge clk) begin repeat (100) tk; y <= n; end endmodule
//--- w9
module t(input clk, input [7:0] d, b, output logic [7:0] y); logic [7:0] m [128]; always @(posedge clk) begin for (int i = 1; i < 128; i++) m[i] <= m[i-1]; m[0] <= d; y <= m[127]; end endmodule
//--- w10
module t(input clk, input en, input [7:0] d, b, output logic [7:0] y); logic [7:0] m [128], n [128]; always_comb begin n = m; for (int i = 1; i < 128; i++) if (en) n[i] = m[i-1]; n[0] = d; end always @(posedge clk) begin m <= n; y <= m[127]; end endmodule
//--- w11
module t(input clk, input en, input [7:0] d, b, output logic [7:0] y); logic [7:0] ln [2], pr [2]; logic [7:0] ac; always_ff @(posedge clk) begin ac = 0; for (int x = 0; x < 80; x++) begin pr <= ln; ln[0] <= d ^ x; ln[1] <= ln[0]; ac = ac + pr[1]; end y <= ac; end endmodule
