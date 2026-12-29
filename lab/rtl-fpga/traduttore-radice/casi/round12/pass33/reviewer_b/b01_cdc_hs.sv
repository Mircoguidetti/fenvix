module sync #(parameter N = 2, W = 1)(input clk, rst_n, input [W-1:0] d, output [W-1:0] q); (* ASYNC_REG = "TRUE" *) logic [N-1:0][W-1:0] s; always_ff @(posedge clk or negedge rst_n) if (!rst_n) s <= '0; else s <= {s[N-2:0], d}; assign q = s[N-1]; endmodule
module hs #(parameter W = 16)(input ca, cb, rst_n, input va, output ra, input [W-1:0] da, output logic vb, output logic [W-1:0] db);
  logic req, ack, rq, aq; logic [W-1:0] hold; sync #(3) s0(cb, rst_n, req, rq); sync s1(ca, rst_n, ack, aq); assign ra = req == aq;
  always_ff @(posedge ca or negedge rst_n) if (!rst_n) req <= 0; else if (va && ra) begin req <= ~req; hold <= da; end
  always_ff @(posedge cb or negedge rst_n) if (!rst_n) {ack, vb} <= 0; else begin ack <= rq; vb <= ack ^ rq; if (ack ^ rq) db <= hold; end
endmodule
module t(input ca, cb, por, input va, output ra, input [15:0] da, output vb, output [15:0] db, output logic [7:0] cnt, output logic [15:0] sum);
  logic [1:0] rs; always_ff @(posedge ca or posedge por) if (por) rs <= 0; else rs <= {rs[0], 1'b1}; wire rst_n = rs[1];
  hs u(.*); always_ff @(posedge cb or negedge rst_n) if (!rst_n) begin cnt <= 0; sum <= 0; end else if (vb) begin cnt <= cnt + 1; sum <= sum + db; end
endmodule
