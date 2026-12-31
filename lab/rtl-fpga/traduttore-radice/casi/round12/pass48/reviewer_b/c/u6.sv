// clock divider + mux glitch free + generated clocks + reset synchronizer chain
module t(input clk, rst_n, input sel, input [3:0] d, output reg [3:0] q, qd, output co, output reg [7:0] cnt2);
  reg [1:0] dv; always @(posedge clk or negedge rst_n) if (!rst_n) dv <= 0; else dv <= dv+1; wire c2 = dv[0], c4 = dv[1];
  reg s2a, s2b, s4a, s4b; always @(posedge c2 or negedge rst_n) if (!rst_n) s2a<=0; else s2a <= ~sel & ~s4b; always @(negedge c2 or negedge rst_n) if (!rst_n) s2b<=0; else s2b<=s2a;
  always @(posedge c4 or negedge rst_n) if (!rst_n) s4a<=0; else s4a <= sel & ~s2b; always @(negedge c4 or negedge rst_n) if (!rst_n) s4b<=0; else s4b<=s4a;
  assign co = (c2&s2b)|(c4&s4b); reg [1:0] rs; always @(posedge co or negedge rst_n) if (!rst_n) rs<=0; else rs<={rs[0],1'b1};
  always @(posedge co or negedge rs[1]) if (!rs[1]) q<=0; else q<=d+q; always @(posedge clk) qd<=q; always @(posedge co) cnt2 <= rst_n ? cnt2+1 : 0;
endmodule
