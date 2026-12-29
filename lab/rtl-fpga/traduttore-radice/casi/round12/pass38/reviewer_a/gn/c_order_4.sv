
module c_order_4(input clk, input clk2, input rst_n, input en, input sel, input [5:0] d, input [5:0] e, output [41:0] o, output [4:0] p);
  reg [5:0] q1;
  always_ff @(posedge clk iff e[5]) if (sel) q1 <= (q1 | d);
  reg [5:0] q2;
  always @(posedge clk or negedge rst_n) if (!rst_n) q2 <= 6'h2a; else if (!rst_n) q2 <= 6'h2a; else q2 <= q2;
  reg [5:0] t3; always @(posedge clk2 or negedge rst_n) if (!rst_n) t3 = 6'd0; else t3 = (d | q2);
  reg [5:0] q4;
  always @(posedge clk) if (sel) q4 <= (e[0] ? e : e); else q4 <= q2;
  reg [5:0] t5; always @(posedge clk) t5 = e;
  reg [5:0] t6; always @(posedge clk) t6 = (t6 ^ e);
  reg f7; always @(posedge clk or negedge rst_n) if (!rst_n) f7 <= 1; else f7 <= (en & q1[1]);
  reg a8 = 0; always @(posedge clk) a8 = ~a8;
  reg f9 = 0; always @(posedge a8) f9 <= (~a8);
  reg [5:0] q10;
  always @(posedge clk) if ((~sel)) q10 <= q1; else q10 <= (q10 | 6'd0);
  assign o = {q1, q2, t3, q4, t5, t6, q10}; assign p = {en, sel, f7, a8, f9};
endmodule
