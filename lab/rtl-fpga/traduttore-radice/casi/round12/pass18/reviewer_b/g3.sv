module t_aelse(input clk, input rst, input v, input [7:0] d, output logic [7:0] cnt, output bad);
  logic [7:0] g; always_ff @(posedge clk) if (rst) cnt <= 0; else begin if (v) assert (d != 8'hff); else cnt <= cnt + 1; end
  always_ff @(posedge clk) if (rst) g <= 0; else if (!v) g <= g + 1; assign bad = g != cnt; endmodule
module t_wor(input [3:0] a, b, output [3:0] y, output bad); wor [3:0] w; assign w[0] = a[0]; assign w[0] = b[0]; assign w[3:1] = a[3:1]; assign w[3:1] = b[3:1]; assign y = w; assign bad = y != (a | b); endmodule
module sub #(parameter P = 1, parameter Q = 3)(output [7:0] w); assign w = $bits(P); endmodule
module t_past0(input clk, input [7:0] a, output logic [7:0] y); logic [7:0] r = 8'h55; always_ff @(posedge clk) begin r <= a; y <= $past(r); end endmodule
module t_stable(input clk, input [7:0] a, output logic y); logic [7:0] mode = 8'h55; logic init = 0; always_ff @(posedge clk) begin y <= $changed(mode) | y; end endmodule
module t_shc(input clk, input en, input [7:0] a, output logic [7:0] y, output bad);  // delay line with blocking writes, variable name used elsewhere
  logic [7:0] dl [0:3]; logic [7:0] g0, g1, g2, g3;
  always @(posedge clk) if (en) begin dl[1:3] = dl[0:2]; dl[0] = a; end assign y = dl[3];
  always @(posedge clk) if (en) begin g0 <= a; g1 <= g0; g2 <= g1; g3 <= g2; end assign bad = y != g3; endmodule
module t_shc4(input clk, input en, input [7:0] a, output logic [7:0] y, output bad);
  logic [7:0] dl [4]; logic [7:0] g0, g1, g2, g3;
  always @(posedge clk) if (en) begin dl = '{a, dl[0], dl[1], dl[2]}; end assign y = dl[3];
  always @(posedge clk) if (en) begin g0 <= a; g1 <= g0; g2 <= g1; g3 <= g2; end assign bad = y != g3; endmodule
module t_shc5(input clk, input en, input [7:0] a, output logic [7:0] y, output bad);
  logic [7:0] dl [4]; logic [7:0] g0, g1, g2, g3;
  always @(posedge clk) if (en) begin dl <= '{a, dl[0], dl[1], dl[2]}; end assign y = dl[3];
  always @(posedge clk) if (en) begin g0 <= a; g1 <= g0; g2 <= g1; g3 <= g2; end assign bad = y != g3; endmodule
module t_tern(input s, input [7:0] a, b, output [15:0] y, output bad); logic [7:0] v [2]; always_comb begin v = '{a, b}; if (s) v = '{v[1], v[0]}; end assign y = {v[0], v[1]}; assign bad = y != (s ? {b, a} : {a, b}); endmodule
module t_fn(input [7:0] a, b, output [15:0] y, output bad); typedef logic [7:0] p_t [2]; function automatic p_t sw(input p_t x); return '{x[1], x[0]}; endfunction p_t v; always_comb begin v = '{a, b}; v = sw(v); end assign y = {v[0], v[1]}; assign bad = y != {b, a}; endmodule
module t_ascp(input [3:0] en, output [0:3] y, output bad); logic [0:3][7:0] w; assign w = '{8'd1, 8'd2, 8'd3, 8'd4}; assign y = {w[0] == 1, w[1] == 2, w[2] == 3, w[3] == 4}; assign bad = y != 15; endmodule
module t_ascr(input [2:0] a, output [1:3] y, output bad); assign y = '{a[2], a[1], a[0]}; assign bad = y != a; endmodule
module t_desc(input [2:0] a, output [2:0] y, output bad); assign y = '{a[2], a[1], a[0]}; assign bad = y != a; endmodule
module t_pastself(input clk, input [1:0] rq, output logic [1:0] y, output bad); logic [1:0] p, g; always_ff @(posedge clk) begin p <= rq; g <= rq & ~p; end
  for (genvar i = 0; i < 2; i++) begin : ch logic req; assign req = rq[i]; always_ff @(posedge clk) y[i] <= req & ~$past(req); end assign bad = y != g; endmodule
module edg(input clk, input b, output logic y); always_ff @(posedge clk) y <= $rose(b); endmodule
module t_edgmod(input clk, input [3:0] btn, output [3:0] y, output bad); logic [3:0] p, g; always_ff @(posedge clk) begin p <= btn; g <= btn & ~p; end
  for (genvar i = 0; i < 4; i++) begin : l wire b = btn[i]; edg e(clk, b, y[i]); end assign bad = y != g; endmodule
module t_pastidx(input clk, input [3:0] btn, output logic [3:0] y, output bad); logic [3:0] p, g; always_ff @(posedge clk) begin p <= btn; g <= btn & ~p; end
  for (genvar i = 0; i < 4; i++) begin : l always_ff @(posedge clk) y[i] <= $rose(btn[i]); end assign bad = y != g; endmodule
