
module case_10304904(input clk, input clk2, input clk3, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [35:0] o, output [4:0] p);
  reg div1 = 0; always @(posedge clk or negedge rst_n) if (!rst_n) div1 <= 0; else div1 <= ~div1;
  reg [5:0] t2; always @(posedge clk) t2 = e;
  reg f3 = 0; always @(posedge clk) f3 <= en;
  localparam q4_on = 0; reg [5:0] q4 = 6'h2a;
  reg [5:0] q4_m [0:3]; always @(posedge clk2) if (q4_on && (sel ^ (sel ^ t2[0]))) q4_m[d[1:0]] <= t2; always @* q4 = q4_m[t2[1:0]];
  wire [5:0] w5 = (f3 ? t2 : d);
  reg a6 = 0; reg [5:0] q7; always @(posedge clk2) begin a6 = (~div1); q7 <= t2; end
  reg [5:0] l8; always_latch if (!a6) l8 = (e | d);
  reg [5:0] q9;
  always @(negedge clk or negedge rst_n) if (!rst_n) q9 <= 6'd5; else if (en) q9 <= d;
  assign o = {t2, q4, w5, q7, l8, q9}; assign p = {en, sel, div1, f3, a6};
endmodule
