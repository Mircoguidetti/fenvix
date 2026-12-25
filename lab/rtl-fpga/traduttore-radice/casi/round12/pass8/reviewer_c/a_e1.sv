module t(input clk, input rst, input go, input [2:0] sel, output logic [3:0] q, output logic [3:0] nx, output logic [3:0] pv, output logic [2:0] cnt);
  typedef enum logic [3:0] {A=4'd1,B=4'd3,C=4'd9,D=4'd12,E=4'd15} st_t;
  st_t s;
  always_ff @(posedge clk or posedge rst) if (rst) s <= A; else if (go) s <= sel[0] ? s.next() : sel[1] ? s.prev(2) : s.next(3); else s <= st_t'({sel,1'b1});
  assign q = s; assign nx = s.next; assign pv = s.prev(); 
  always_comb begin cnt = 0; for (st_t e = e.first; ; e = e.next) begin if (e == s) cnt = cnt + 1; if (e == e.last) break; end end
endmodule
