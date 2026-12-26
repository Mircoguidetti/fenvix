module w1(input clk, input w, input [8:0] s, output logic [31:0] y); logic [31:0] t [512] = '{default: 32'd0}; always_ff @(posedge clk) begin y <= t[s]; if (w) t[s] <= y + 1; end endmodule
module w2(input clk, input w, input [8:0] s, output logic [31:0] y); logic [31:0] t [512]; initial t = '{default: 32'd5}; always_ff @(posedge clk) begin y <= t[s]; if (w) t[s] <= y + 1; end endmodule
module w3(input clk, input w, input [7:0] a, input [8:0] s, output logic [31:0] y); logic [31:0] t [300]; always_comb begin t = '{default: a}; t[s] = 3; end assign y = t[a]; endmodule
module w4(input clk, input rst, input w, input [8:0] s, output logic [31:0] y); logic [31:0] t [512]; always_ff @(posedge clk) if (rst) t <= '{default: '0}; else begin y <= t[s]; if (w) t[s] <= y + 1; end endmodule
module w5(input clk, input w, input [8:0] s, output logic [7:0] y); logic [7:0] t [300][2] = '{default: '{8'd1, 8'd2}}; always_ff @(posedge clk) begin y <= t[s][w]; if (w) t[s][0] <= y + 1; end endmodule
module w6(input clk, input w, input [8:0] s, output logic [7:0] y); logic [7:0] t [257] = '{3: 8'd7, default: 8'd1}; always_ff @(posedge clk) begin y <= t[s]; if (w) t[s] <= y + 1; end endmodule
module w7(input clk, input w, input [11:0] s, output logic [7:0] y); logic [7:0] t [4096] = '{default: 8'd0}; always_ff @(posedge clk) begin y <= t[s]; if (w) t[s] <= y + 1; end endmodule
